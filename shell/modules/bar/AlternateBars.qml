import Quickshell
import qs.theme

Scope {
    Variants {
        model: Theme.hypr ? Quickshell.screens : []

        HyprBar {}
    }

    Variants {
        model: Theme.layout === "dock" ? Quickshell.screens : []

        MenuBar {}
    }

    Variants {
        model: Theme.layout === "gnome" ? Quickshell.screens : []

        TopBar {}
    }

    Variants {
        model: Theme.layout === "panel" ? Quickshell.screens : []

        Panel {}
    }

    Variants {
        model: Theme.layout === "dock" ? Quickshell.screens : []

        Dock {}
    }
}
