import Quickshell
import Quickshell.Io

ShellRoot {
    // Her monitore bir bar
    Variants {
        model: Quickshell.screens
        Bar {
            onLauncherRequested: launcher.toggle()
            onPanelRequested: panel.toggle()
            onNotifsRequested: panel.toggleNotifs()
        }
    }

    // Duvar kagidi ustundeki saat ve ses cubuklari
    Variants {
        model: Quickshell.screens
        Desktop {}
    }

    // Alttaki cam gorev cubugu
    Variants {
        model: Quickshell.screens
        Taskbar {
            menuOpen: taskMenu.open
            onLauncherRequested: launcher.toggle()
            onMenuRequested: (app, x) => taskMenu.show(app, x)
        }
    }
    TaskbarMenu { id: taskMenu }

    Launcher { id: launcher; onWallpapersRequested: walls.open = true; onShortcutsRequested: keysMenu.open = true; onOpenChanged: if (open) panel.open = false }
    ControlPanel { id: panel }
    WallpaperPicker { id: walls; onOpenChanged: if (open) { panel.open = false; launcher.open = false } }
    PowerMenu { onOpenChanged: if (open) { panel.open = false; launcher.open = false; walls.open = false; keysMenu.open = false } }
    Shortcuts { id: keysMenu; onOpenChanged: if (open) { panel.open = false; launcher.open = false; walls.open = false } }
    NotifPopups {}
    VolumeOsd { quiet: panel.open }

    // Terminalden / kisayoldan: qs -c kabuk ipc call launcher toggle
    IpcHandler {
        target: "launcher"
        function toggle(): void { launcher.toggle() }
    }
    IpcHandler {
        target: "panel"
        function toggle(): void { launcher.open = false; panel.toggle() }
        function notifications(): void { launcher.open = false; panel.toggleNotifs() }
        function page(n: int): void { launcher.open = false; panel.open = true; panel.page = n }
    }
    IpcHandler {
        target: "wallpaper"
        function toggle(): void { walls.toggle() }
    }
    IpcHandler {
        target: "power"
        function toggle(): void { Ui.powerOpen = !Ui.powerOpen }
    }
    IpcHandler {
        target: "shortcuts"
        function toggle(): void { keysMenu.toggle() }
    }
    IpcHandler {
        target: "taskbar"
        function pin(id: string): void { Pins.toggle(id) }
        function menu(id: string): void { taskMenu.show(id, taskMenu.screen.width / 2) }
        function closeMenu(): void { taskMenu.open = false }
    }
}
