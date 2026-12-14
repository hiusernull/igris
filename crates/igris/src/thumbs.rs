use crate::json;
use crate::sway;
use image::{RgbImage, imageops};
use std::collections::HashMap;
use std::fs::{self, File};
use std::io::{Read, Seek, SeekFrom};
use std::os::fd::AsFd;
use std::path::{Path, PathBuf};
use wayland_client::protocol::{wl_buffer, wl_registry, wl_shm, wl_shm_pool};
use wayland_client::{
    Connection, Dispatch, EventQueue, Proxy, QueueHandle, WEnum, event_created_child,
};
use wayland_protocols::ext::foreign_toplevel_list::v1::client::{
    ext_foreign_toplevel_handle_v1::{self, ExtForeignToplevelHandleV1},
    ext_foreign_toplevel_list_v1::{self, ExtForeignToplevelListV1},
};
use wayland_protocols::ext::image_capture_source::v1::client::{
    ext_foreign_toplevel_image_capture_source_manager_v1::ExtForeignToplevelImageCaptureSourceManagerV1,
    ext_image_capture_source_v1::ExtImageCaptureSourceV1,
};
use wayland_protocols::ext::image_copy_capture::v1::client::{
    ext_image_copy_capture_frame_v1::{self, ExtImageCopyCaptureFrameV1},
    ext_image_copy_capture_manager_v1::{ExtImageCopyCaptureManagerV1, Options},
    ext_image_copy_capture_session_v1::{self, ExtImageCopyCaptureSessionV1},
};

#[derive(Default)]
struct State {
    shm: Option<wl_shm::WlShm>,
    list: Option<ExtForeignToplevelListV1>,
    sources: Option<ExtForeignToplevelImageCaptureSourceManagerV1>,
    copier: Option<ExtImageCopyCaptureManagerV1>,
    handles: Vec<(ExtForeignToplevelHandleV1, String)>,
    size: Option<(u32, u32)>,
    format: Option<wl_shm::Format>,
    sized: bool,
    result: Option<bool>,
}

pub fn run(args: &[String]) -> Result<(), String> {
    let dir = PathBuf::from(args.first().ok_or("usage: igris thumbs <dir> [width]")?);
    let width: u32 = args.get(1).and_then(|w| w.parse().ok()).unwrap_or(360);
    fs::create_dir_all(&dir).map_err(|e| format!("{}: {e}", dir.display()))?;
    let ids = identifiers()?;
    let connection = Connection::connect_to_env().map_err(|e| format!("wayland: {e}"))?;
    let mut queue: EventQueue<State> = connection.new_event_queue();
    let handle = queue.handle();
    connection.display().get_registry(&handle, ());
    let mut state = State::default();
    for _ in 0..2 {
        queue
            .roundtrip(&mut state)
            .map_err(|e| format!("wayland: {e}"))?;
    }
    let (Some(shm), Some(sources), Some(copier)) = (
        state.shm.clone(),
        state.sources.clone(),
        state.copier.clone(),
    ) else {
        return Err("thumbs: the compositor cannot capture windows".into());
    };
    let mut done = Vec::new();
    for (toplevel, identifier) in state.handles.clone() {
        let Some(id) = ids.get(&identifier) else {
            continue;
        };
        let source = sources.create_source(&toplevel, &handle, ());
        let session = copier.create_session(&source, Options::empty(), &handle, ());
        state.size = None;
        state.sized = false;
        state.format = None;
        while !state.sized {
            queue
                .blocking_dispatch(&mut state)
                .map_err(|e| format!("wayland: {e}"))?;
        }
        if let (Some((w, h)), Some(format)) =
            (state.size.filter(|(w, h)| *w > 0 && *h > 0), state.format)
            && let Some(image) = grab(
                &mut queue,
                &mut state,
                &handle,
                &shm,
                &session,
                (w, h),
                format,
            )?
        {
            let height = (h as u64 * width as u64 / w as u64).max(1) as u32;
            let small = imageops::thumbnail(&image, width.min(w), height.min(h));
            let path = dir.join(format!("{id}.jpg"));
            let draft = dir.join(format!("{id}.part.jpg"));
            if small.save(&draft).is_ok() && fs::rename(&draft, &path).is_ok() {
                done.push(id.to_string());
            }
        }
        session.destroy();
        source.destroy();
    }
    sweep(&dir, &ids);
    println!("[{}]", done.join(","));
    Ok(())
}

fn grab(
    queue: &mut EventQueue<State>,
    state: &mut State,
    handle: &QueueHandle<State>,
    shm: &wl_shm::WlShm,
    session: &ExtImageCopyCaptureSessionV1,
    (w, h): (u32, u32),
    format: wl_shm::Format,
) -> Result<Option<RgbImage>, String> {
    let bytes = w as usize * h as usize * 4;
    let mut file = memory(bytes as u64)?;
    let pool = shm.create_pool(file.as_fd(), bytes as i32, handle, ());
    let buffer = pool.create_buffer(0, w as i32, h as i32, w as i32 * 4, format, handle, ());
    let frame = session.create_frame(handle, ());
    frame.attach_buffer(&buffer);
    frame.damage_buffer(0, 0, w as i32, h as i32);
    frame.capture();
    state.result = None;
    while state.result.is_none() {
        queue
            .blocking_dispatch(state)
            .map_err(|e| format!("wayland: {e}"))?;
    }
    let mut image = None;
    if state.result == Some(true) {
        let mut raw = vec![0u8; bytes];
        file.seek(SeekFrom::Start(0)).map_err(|e| e.to_string())?;
        file.read_exact(&mut raw).map_err(|e| e.to_string())?;
        image = RgbImage::from_raw(w, h, rgb(&raw, swapped(format)));
    }
    frame.destroy();
    buffer.destroy();
    pool.destroy();
    Ok(image)
}

fn swapped(format: wl_shm::Format) -> bool {
    matches!(format, wl_shm::Format::Xrgb8888 | wl_shm::Format::Argb8888)
}

fn known(format: wl_shm::Format) -> bool {
    swapped(format) || matches!(format, wl_shm::Format::Xbgr8888 | wl_shm::Format::Abgr8888)
}

pub fn rgb(raw: &[u8], swap: bool) -> Vec<u8> {
    raw.as_chunks::<4>()
        .0
        .iter()
        .flat_map(|p| {
            if swap {
                [p[2], p[1], p[0]]
            } else {
                [p[0], p[1], p[2]]
            }
        })
        .collect()
}

fn memory(size: u64) -> Result<File, String> {
    let base = std::env::var("XDG_RUNTIME_DIR").unwrap_or_else(|_| "/tmp".into());
    let path = Path::new(&base).join(format!("igris-thumb-{}", std::process::id()));
    let file = File::options()
        .read(true)
        .write(true)
        .create(true)
        .truncate(true)
        .open(&path)
        .map_err(|e| format!("{}: {e}", path.display()))?;
    let _ = fs::remove_file(&path);
    file.set_len(size).map_err(|e| e.to_string())?;
    Ok(file)
}

fn identifiers() -> Result<HashMap<String, i64>, String> {
    let tree = json::parse(&sway::tree()?).ok_or("sway: unreadable tree")?;
    let mut out = HashMap::new();
    walk(&tree, &mut out);
    Ok(out)
}

fn walk(node: &json::Value, out: &mut HashMap<String, i64>) {
    let identifier = node.str("foreign_toplevel_identifier");
    if !identifier.is_empty() {
        out.insert(identifier.to_string(), node.num("id") as i64);
    }
    for key in ["nodes", "floating_nodes"] {
        for child in node.list(key) {
            walk(child, out);
        }
    }
}

fn sweep(dir: &Path, ids: &HashMap<String, i64>) {
    let Ok(entries) = fs::read_dir(dir) else {
        return;
    };
    for entry in entries.flatten() {
        let name = entry.file_name().to_string_lossy().to_string();
        let alive = name
            .strip_suffix(".jpg")
            .and_then(|n| n.parse::<i64>().ok())
            .is_some_and(|id| ids.values().any(|v| *v == id));
        if !alive {
            let _ = fs::remove_file(entry.path());
        }
    }
}

impl Dispatch<wl_registry::WlRegistry, ()> for State {
    fn event(
        state: &mut Self,
        registry: &wl_registry::WlRegistry,
        event: wl_registry::Event,
        _: &(),
        _: &Connection,
        handle: &QueueHandle<Self>,
    ) {
        if let wl_registry::Event::Global {
            name, interface, ..
        } = event
        {
            match interface.as_str() {
                "wl_shm" => state.shm = Some(registry.bind(name, 1, handle, ())),
                "ext_foreign_toplevel_list_v1" => {
                    state.list = Some(registry.bind(name, 1, handle, ()))
                }
                "ext_foreign_toplevel_image_capture_source_manager_v1" => {
                    state.sources = Some(registry.bind(name, 1, handle, ()))
                }
                "ext_image_copy_capture_manager_v1" => {
                    state.copier = Some(registry.bind(name, 1, handle, ()))
                }
                _ => {}
            }
        }
    }
}

impl Dispatch<ExtForeignToplevelListV1, ()> for State {
    fn event(
        state: &mut Self,
        _: &ExtForeignToplevelListV1,
        event: ext_foreign_toplevel_list_v1::Event,
        _: &(),
        _: &Connection,
        _: &QueueHandle<Self>,
    ) {
        if let ext_foreign_toplevel_list_v1::Event::Toplevel { toplevel } = event {
            state.handles.push((toplevel, String::new()));
        }
    }

    event_created_child!(State, ExtForeignToplevelListV1, [
        ext_foreign_toplevel_list_v1::EVT_TOPLEVEL_OPCODE => (ExtForeignToplevelHandleV1, ()),
    ]);
}

impl Dispatch<ExtForeignToplevelHandleV1, ()> for State {
    fn event(
        state: &mut Self,
        proxy: &ExtForeignToplevelHandleV1,
        event: ext_foreign_toplevel_handle_v1::Event,
        _: &(),
        _: &Connection,
        _: &QueueHandle<Self>,
    ) {
        if let ext_foreign_toplevel_handle_v1::Event::Identifier { identifier } = event
            && let Some(entry) = state.handles.iter_mut().find(|(h, _)| h.id() == proxy.id())
        {
            entry.1 = identifier;
        }
    }
}

impl Dispatch<ExtImageCopyCaptureSessionV1, ()> for State {
    fn event(
        state: &mut Self,
        _: &ExtImageCopyCaptureSessionV1,
        event: ext_image_copy_capture_session_v1::Event,
        _: &(),
        _: &Connection,
        _: &QueueHandle<Self>,
    ) {
        match event {
            ext_image_copy_capture_session_v1::Event::BufferSize { width, height } => {
                state.size = Some((width, height))
            }
            ext_image_copy_capture_session_v1::Event::ShmFormat {
                format: WEnum::Value(format),
            } if known(format) && state.format.is_none() => {
                state.format = Some(format);
            }
            ext_image_copy_capture_session_v1::Event::Done
            | ext_image_copy_capture_session_v1::Event::Stopped => state.sized = true,
            _ => {}
        }
    }
}

impl Dispatch<ExtImageCopyCaptureFrameV1, ()> for State {
    fn event(
        state: &mut Self,
        _: &ExtImageCopyCaptureFrameV1,
        event: ext_image_copy_capture_frame_v1::Event,
        _: &(),
        _: &Connection,
        _: &QueueHandle<Self>,
    ) {
        match event {
            ext_image_copy_capture_frame_v1::Event::Ready => state.result = Some(true),
            ext_image_copy_capture_frame_v1::Event::Failed { .. } => state.result = Some(false),
            _ => {}
        }
    }
}

macro_rules! silent {
    ($($kind:ty),*) => {
        $(impl Dispatch<$kind, ()> for State {
            fn event(_: &mut Self, _: &$kind, _: <$kind as Proxy>::Event, _: &(), _: &Connection, _: &QueueHandle<Self>) {}
        })*
    };
}

silent!(
    wl_shm::WlShm,
    wl_shm_pool::WlShmPool,
    wl_buffer::WlBuffer,
    ExtForeignToplevelImageCaptureSourceManagerV1,
    ExtImageCaptureSourceV1,
    ExtImageCopyCaptureManagerV1
);

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn swaps_blue_and_red() {
        assert_eq!(
            rgb(&[1, 2, 3, 255, 4, 5, 6, 0], true),
            vec![3, 2, 1, 6, 5, 4]
        );
        assert_eq!(rgb(&[1, 2, 3, 255], false), vec![1, 2, 3]);
    }
}
