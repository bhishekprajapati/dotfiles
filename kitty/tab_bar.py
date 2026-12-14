# pyright: reportMissingImports=false
import glob
import socket
import time
from collections import deque
from datetime import datetime

from kitty.boss import get_boss
from kitty.fast_data_types import Screen, add_timer, get_options
from kitty.tab_bar import DrawData, ExtraData, TabBarData, as_rgb
from kitty.utils import color_as_int

SPARK = "▁▂▃▄▅▆▇█"
HISTORY = 8
METER = 5
WARN = as_rgb(0xF2C14E)
CRIT = as_rgb(0xFF4D6D)
HOST = socket.gethostname()


def color(name: str) -> int:
    return as_rgb(color_as_int(getattr(get_options(), name)))


def read(path: str) -> str:
    try:
        with open(path) as f:
            return f.read().strip()
    except OSError:
        return ""


class Stats:
    def __init__(self) -> None:
        self.cpu_prev = self.cpu_sample()
        self.net_prev = self.net_sample()
        self.stamp = time.monotonic()
        self.cpu_history: deque[float] = deque([0.0] * HISTORY, maxlen=HISTORY)
        self.cpu = 0.0
        self.mem = 0.0
        self.down = 0.0
        self.up = 0.0

    @staticmethod
    def cpu_sample() -> tuple[int, int]:
        fields = [int(x) for x in read("/proc/stat").splitlines()[0].split()[1:]]
        return fields[3] + fields[4], sum(fields)

    @staticmethod
    def net_sample() -> tuple[int, int]:
        rx = tx = 0
        for line in read("/proc/net/dev").splitlines()[2:]:
            name, data = line.split(":", 1)
            if name.strip() == "lo":
                continue
            values = data.split()
            rx += int(values[0])
            tx += int(values[8])
        return rx, tx

    def update(self) -> None:
        idle, total = self.cpu_sample()
        d_idle, d_total = idle - self.cpu_prev[0], total - self.cpu_prev[1]
        self.cpu_prev = (idle, total)
        self.cpu = 0.0 if d_total <= 0 else 100 * (1 - d_idle / d_total)
        self.cpu_history.append(self.cpu)

        info = {}
        for line in read("/proc/meminfo").splitlines():
            key, value = line.split(":", 1)
            info[key] = int(value.split()[0])
        total_mem = info.get("MemTotal", 0)
        self.mem = 0.0 if not total_mem else 100 * (1 - info.get("MemAvailable", 0) / total_mem)

        rx, tx = self.net_sample()
        now = time.monotonic()
        elapsed = max(now - self.stamp, 1e-3)
        self.down = (rx - self.net_prev[0]) / elapsed
        self.up = (tx - self.net_prev[1]) / elapsed
        self.net_prev, self.stamp = (rx, tx), now


stats = Stats()
timer_id = None
hidden_marked = False


def human(rate: float) -> str:
    for unit in ("B", "K", "M", "G"):
        if rate < 1024:
            return f"{rate:4.0f}{unit}" if unit == "B" else f"{rate:4.1f}{unit}"
        rate /= 1024
    return f"{rate:4.1f}T"


def level(percent: float, normal: int) -> int:
    if percent >= 85:
        return CRIT
    if percent >= 60:
        return WARN
    return normal


def battery() -> tuple[int, str] | None:
    for path in sorted(glob.glob("/sys/class/power_supply/BAT*")):
        capacity = read(f"{path}/capacity")
        if capacity.isdigit():
            return int(capacity), read(f"{path}/status")
    return None


def right_segments() -> list[tuple[int, list[tuple[int, int, str]]]]:
    fg, muted, accent = color("foreground"), color("color8"), color("color4")
    spark = [
        (level(p, accent), 0, SPARK[min(int(p / 100 * len(SPARK)), len(SPARK) - 1)])
        for p in stats.cpu_history
    ]
    filled = round(stats.mem / 100 * METER)
    segments = [
        (1, [(muted, 0, "cpu "), *spark, (level(stats.cpu, fg), 0, f" {stats.cpu:3.0f}%")]),
        (2, [(muted, 0, "mem "), (level(stats.mem, accent), 0, "█" * filled), (muted, 0, "░" * (METER - filled)), (level(stats.mem, fg), 0, f" {stats.mem:3.0f}%")]),
        (4, [(muted, 0, "net "), (accent, 0, f"↓{human(stats.down)}"), (muted, 0, " "), (fg, 0, f"↑{human(stats.up)}")]),
    ]
    bat = battery()
    if bat is not None:
        percent, status = bat
        tone = CRIT if status == "Discharging" and percent <= 15 else fg
        mark = "" if status == "Charging" else ""
        segments.append((3, [(muted, 0, "bat "), (tone, 0, f"{percent}%"), (WARN, 0, mark)]))
    return segments


def clock_cells() -> list[tuple[int, int, str]]:
    accent, bg = color("color4"), color("background")
    now = datetime.now()
    return [
        (color("color8"), 0, f" {now:%a %d %b} "),
        (accent, 0, "░▒▓"),
        (bg, accent, f" {now:%H:%M:%S} "),
    ]


def layout_right(columns: int) -> list[tuple[int, int, str]]:
    muted = color("color8")
    segments = right_segments()
    clock = clock_cells()
    budget = max(columns // 2, columns - 70)
    while True:
        cells: list[tuple[int, int, str]] = []
        for _, parts in segments:
            cells.extend(parts)
            cells.append((muted, 0, " │ "))
        cells.extend(clock)
        if sum(len(t) for _, _, t in cells) <= budget or not segments:
            return cells
        drop = max(p for p, _ in segments)
        segments = [s for s in segments if s[0] != drop]


def draw_cells(screen: Screen, cells: list[tuple[int, int, str]]) -> None:
    for fg, bg, text in cells:
        screen.cursor.fg = fg
        screen.cursor.bg = bg
        screen.draw(text)
    screen.cursor.fg = 0
    screen.cursor.bg = 0


def draw_logo(screen: Screen) -> None:
    accent, bg = color("color4"), color("background")
    screen.cursor.bold = True
    draw_cells(screen, [(bg, accent, f" λ {HOST} ")])
    screen.cursor.bold = False
    draw_cells(screen, [(accent, 0, "▓▒░ ")])


ICONS = {
    "nvim": "\ue7c5",
    "vim": "\ue7c5",
    "nu": "\uf489",
    "bash": "\uf489",
    "zsh": "\uf489",
    "fish": "\uf489",
    "sh": "\uf489",
    "git": "\ue702",
    "lazygit": "\ue702",
    "python": "\ue606",
    "python3": "\ue606",
    "node": "\ue718",
    "pnpm": "\ue718",
    "npm": "\ue718",
    "cargo": "\ue7a8",
    "btop": "\uf080",
    "htop": "\uf080",
    "claude": "\U000f06a9",
    "codex": "\U000f06a9",
}
SHELL_ICON = "\uf489"
DEFAULT_ICON = "\uf120"


def icon_for(title: str) -> str:
    word = title.split(maxsplit=1)[0] if title.strip() else ""
    if word.startswith(("~", "/")):
        return SHELL_ICON
    return ICONS.get(word.rsplit("/", 1)[-1].lower(), DEFAULT_ICON)


def draw_label(screen: Screen, tab: TabBarData, index: int, max_title_length: int, limit: int, extra_data: ExtraData) -> None:
    accent, bg, fg, muted = color("color4"), color("background"), color("foreground"), color("color8")
    windows = getattr(tab, "num_window_groups", 1)
    count = f" ×{windows}" if windows > 1 else ""
    flag = "!" if tab.needs_attention else "*" if tab.has_activity_since_last_focus else ""
    overhead = 10 + len(count) + len(flag)
    space = limit - screen.cursor.x - overhead
    if space < 1:
        global hidden_marked
        if not hidden_marked:
            screen.cursor.x = max(min(screen.cursor.x, limit - 2), 0)
            draw_cells(screen, [(WARN, 0, " …")])
            hidden_marked = True
        return
    title = tab.title
    room = max(1, min(max_title_length - overhead, space))
    if len(title) > room:
        title = title[: max(room - 1, 0)] + "…"
    icon = icon_for(tab.title)
    next_tab = getattr(extra_data, "next_tab", None)
    if tab.is_active:
        screen.cursor.bold = True
        draw_cells(screen, [
            (bg, accent, f" {index:02d} {icon} {title}{count} "),
            (WARN, 0, flag),
        ])
        screen.cursor.bold = False
        return
    screen.cursor.bold = False
    cells = [
        (muted, 0, f" {index:02d} "),
        (accent, 0, f"{icon} "),
        (fg, 0, title),
        (muted, 0, count),
        (WARN, 0, flag),
        (muted, 0, " "),
    ]
    if next_tab is not None and not next_tab.is_active:
        cells.append((muted, 0, "╱"))
    draw_cells(screen, cells)


def _tick(_timer_id: int | None) -> None:
    stats.update()
    tm = get_boss().active_tab_manager
    if tm is not None:
        tm.mark_tab_bar_dirty()


def draw_tab(
    draw_data: DrawData,
    screen: Screen,
    tab: TabBarData,
    before: int,
    max_title_length: int,
    index: int,
    is_last: bool,
    extra_data: ExtraData,
) -> int:
    global timer_id
    if timer_id is None:
        timer_id = add_timer(_tick, 1.0, True)
    right = layout_right(screen.columns)
    right_len = sum(len(t) for _, _, t in right) + 1
    limit = screen.columns - right_len
    global hidden_marked
    logo = 0
    if index == 1:
        hidden_marked = False
        start = screen.cursor.x
        draw_logo(screen)
        logo = screen.cursor.x - start
    draw_label(screen, tab, index, max(1, max_title_length - logo), limit, extra_data)
    end = screen.cursor.x
    if is_last and not getattr(extra_data, "for_layout", False):
        screen.cursor.x = max(limit, end)
        draw_cells(screen, right)
    return end
