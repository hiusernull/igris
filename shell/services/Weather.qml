pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

Singleton {
    id: root

    property bool ready: false
    property real fetched: 0
    property int temperature: 0
    property int feels: 0
    property int code: 0
    property string condition: ""
    property string place: ""

    property bool night: false
    property var days: []
    property var hours: []
    property int humidity: 0
    property int wind: 0

    function iconFor(code, dark) {
        if (code === 113)
            return dark ? "clear_night" : "clear_day";
        if (code === 116)
            return dark ? "partly_cloudy_night" : "partly_cloudy_day";
        if (code === 119 || code === 122)
            return "cloud";
        if ([143, 248, 260].includes(code))
            return "foggy";
        if ([200, 386, 389, 392, 395].includes(code))
            return "thunderstorm";
        if ([179, 182, 185, 227, 230, 317, 320, 323, 326, 329, 332, 335, 338, 350, 362, 365, 368, 371, 374, 377].includes(code))
            return "weather_snowy";
        return "rainy";
    }

    readonly property string icon: iconFor(code, night)

    function refresh() {
        if (!Settings.weather || fetch.running || Date.now() - fetched < 1800000)
            return;
        fetch.running = true;
    }

    Process {
        id: fetch

        command: ["curl", "-sf", "--max-time", "8", "https://wttr.in/" + encodeURIComponent(Settings.weatherLocation.trim()) + "?format=j1"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const data = JSON.parse(text);
                    const now = data.current_condition[0];
                    root.temperature = Number(now.temp_C);
                    root.feels = Number(now.FeelsLikeC);
                    root.code = Number(now.weatherCode);
                    root.condition = now.weatherDesc?.[0]?.value?.trim() ?? "";
                    root.place = Settings.weatherLocation.trim() || (data.nearest_area?.[0]?.areaName?.[0]?.value ?? "");
                    const hour = new Date().getHours();
                    root.night = hour < 6 || hour >= 20;
                    root.humidity = Number(now.humidity);
                    root.wind = Number(now.windspeedKmph);
                    root.days = (data.weather ?? []).map(d => ({
                                date: d.date,
                                high: Number(d.maxtempC),
                                low: Number(d.mintempC),
                                code: Number(d.hourly?.[4]?.weatherCode ?? 113),
                                rain: Math.max(...(d.hourly ?? []).map(h => Number(h.chanceofrain)))
                            }));
                    const slots = [].concat(...(data.weather ?? []).map(d => (d.hourly ?? []).map(h => ({
                                    at: new Date(d.date + "T00:00:00").getTime() + Number(h.time) / 100 * 3600000,
                                    temp: Number(h.tempC),
                                    code: Number(h.weatherCode),
                                    rain: Number(h.chanceofrain)
                                }))));
                    root.hours = slots.filter(h => h.at > Date.now() - 5400000).slice(0, 8);
                    root.fetched = Date.now();
                    root.ready = true;
                } catch (e) {
                    root.ready = false;
                }
            }
        }
    }

    Connections {
        target: Settings

        function onWeatherLocationChanged() {
            root.fetched = 0;
            fetch.running = false;
            root.refresh();
        }
    }
}
