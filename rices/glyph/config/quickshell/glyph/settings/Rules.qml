pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import qs

// house rules: ~/.config/demonshot/rules.json — единственный источник правды для настроек.
// Правка из Settings пишет файл (writeAdapter) и сама зовёт нужный apply. applyAll зовёт только shell.qml на старте:
// лок (lock.qml) тоже читает Theme → Rules, но ничего не применяет
Singleton {
    id: root

    readonly property string dir: Quickshell.env("HOME") + "/.config/demonshot"
    readonly property alias store: adapter

    // восемь цветов в порядке Theme: void crypt wine plum rose crimson ash bone
    readonly property var palettes: [
        { name: "Demon's Shot", what: "blood & bone", c: ["#0D0B0E", "#151116", "#2B1820", "#4A2236", "#B8487A", "#C7303D", "#7A6870", "#E9DFDD"] },
        { name: "Absinthe", what: "green fairy", c: ["#0B0D0B", "#121612", "#1E2A1F", "#2F4630", "#A9B85A", "#7CC24A", "#6E7A6C", "#E3E6D8"] },
        { name: "Nightshade", what: "poison bloom", c: ["#0C0B10", "#131119", "#221A30", "#3A2852", "#8E6BD8", "#B04BD6", "#706A80", "#E4DFEA"] },
        { name: "Holy Water", what: "cold blessing", c: ["#0A0C10", "#11151B", "#1A2433", "#263C57", "#5E9BD1", "#3F7FE0", "#687687", "#DDE4EA"] },
        { name: "Rust", what: "old iron", c: ["#0E0B09", "#17120F", "#2E1D14", "#4D2E1C", "#D08A3E", "#D1532A", "#7E6E62", "#EADFD3"] },
        { name: "Gilded", what: "altar gold", c: ["#0D0C0A", "#16140F", "#2E2716", "#4A3D1E", "#B88A4A", "#D9A43A", "#7A7262", "#EDE5D3"] },
        { name: "Ghost", what: "no color left", c: ["#0C0C0D", "#141416", "#26262A", "#3A3A40", "#9A9AA6", "#E9E9EE", "#6E6E76", "#E2E2E6"] }
    ]
    readonly property var pal: palettes[adapter.palette] ?? palettes[0]

    // ждём файл при создании синглтона: иначе первый, кто прочтёт store (glyph на старте), получит умолчания, а не rules.json
    Component.onCompleted: file.waitForJob()

    FileView {
        id: file
        path: root.dir + "/rules.json"
        blockLoading: true
        watchChanges: true
        onFileChanged: this.reload()
        // запись — раз в конце хода: writeAdapter() на каждое поле подряд путает соседние (пресет меняет четыре разом)
        onAdapterUpdated: { root.rev++; Qt.callLater(file.writeAdapter); }
        onLoadFailed: err => { if (err === FileViewError.FileNotFound) this.writeAdapter(); } // первый запуск: файл с умолчаниями

        // умолчания — как в hypr-конфиге сейчас, чтобы первый запуск ничего не сдвинул
        JsonAdapter {
            id: adapter
            // Display
            property real monScale: 0      // 0 — auto, решает hypr
            property int refresh: 0        // 0 — самые высокие герцы экрана, как mode = "highres" в hyprland.lua
            property string main: ""       // чей monScale и refresh (Rules.mon); пусто — решит первое чтение мониторов
            // остальные экраны, если их крутили в prefs, по Rules.key: { "TS2700-S6-1": { scale: 1, refresh: 144, pos: [-560, -1440] } };
            // pos — от главного, он тогда в 0x0
            property var outs: ({})
            property int brightness: 62
            property bool night: false
            property int warmth: 4300
            property int gapsIn: 6
            property int gapsOut: 14
            property int border: 2
            property int rounding: 0
            property bool blur: true
            property bool shadow: true
            property bool motion: true
            property bool ultra: false   // режим ultra (setMode 0): 60 Гц и без украшений поверх настроек
            property bool game: false    // игровой, как в caelestia: без анимаций, blur, теней, зазоров и скруглений, tearing (Theme.apply)
            // Colors
            property int palette: 0
            property bool paintHypr: true
            property bool paintKitty: true
            // Input — как в hyprland/input.lua
            property int kbSwitch: 0      // индекс в switches
            property int repeatDelay: 250
            property int repeatRate: 35
            property bool natural: true
            property bool tap: true
            property bool typingOff: false
            property int scroll: 30       // % — scroll_factor 0.3
            property int sens: 0          // -100…100 → sensitivity -1…1
            property bool flat: false
            // Idle: минуты, 0 — никогда
            property int lockAfter: 3
            property int dpmsAfter: 5
            property int sleepAfter: 10
            property bool hibernate: true // suspend-then-hibernate
            // System
            property bool roman: true
            // Notices. Тишина (её же ставят обереги): обычные уведомления не показываются, критические — всегда
            property bool dnd: false
            property int noteTime: 6      // с, если приложение не задало своё; 0 — ждут, пока не смахнут
            property int noteDeck: 5      // сколько видно в колоде

            // ---- Extensions (Carto fork) -------------------------------------
            // `ext` is the master switch. With it off every applier below emits
            // the values upstream Glyph ships, so the rice looks exactly as it
            // did before any of this existed.
            property bool ext: false

            // Borders
            property int borderMode: 0            // 0 theme · 1 gradient · 2 custom
            property int gradAngle: 135
            property string borderActive: "#F2F2F2"
            property string borderInactive: "#2A2A2A"

            // Decoration
            property int roundPower: 2
            property int blurSize: 8
            property int blurPasses: 2
            property bool blurXray: false
            property int blurVibrancy: 17         // % -> 0.17
            property bool blurPopups: true
            property int shadowRange: 10
            property int shadowPower: 4
            property int opacityActive: 100       // %
            property int opacityInactive: 100
            property int dimInactive: 0           // %, 0 = off

            // Layout
            property int gapsWs: 15
            property bool barPeek: false          // bar hides, hovering the edge reveals it

            // Motion
            property int animSpeed: 100           // % of base speed
            property int wsStyle: 0               // index into Rules.wsStyles
            property int animCurve: 0             // index into Rules.curves

            // GTK 2/3/4 colour sync
            property int gtkMode: 0               // 0 off · 1 mono+accent · 2 wallpaper · 3 palette · 4 rewaita

            // Which axis gestures.lua was last told to use. Tracked here rather
            // than read back from the state file: FileView.text() comes back
            // empty on first load, which made swipe() think it was already in
            // the right axis and skip the write.
            property string swipeAxis: "vertical"
        }
    }

    // kitty: include-файл с цветами палитры (kitty.conf подключает его), SIGUSR1 — перечитать конфиг
    FileView { id: kitty; path: root.dir + "/kitty.conf"; printErrors: false }

    function hypr(lua) { Quickshell.execDetached(["hyprctl", "eval", lua]); }

    // мониторы из hyprctl monitors all — включённые и не зеркала: w × h и rates — текущий режим и его частоты, x, y, lw × lh —
    // где он и сколько в нём логических px (повёрнутый — наоборот)
    property var mons: []
    // главный — его ставят monScale и refresh (их читает и demonshot): встроенный, даже выключенный (крышка в доке), а нет его —
    // первый. Помнится в store.main моделью (нет её — портом): на десктопе порядок экранов меняется с подключением, а кабель
    // переезжает в другой порт или док — масштаб не должен уйти другому. Старое store.main — имя порта, его тоже ищем
    property string first: ""
    readonly property var mon: mons.find(m => m.name === (store.main || first)) ?? mons.find(m => m.model && m.model === (store.main || first))
        ?? { name: "", w: 0, h: 0, x: 0, y: 0, lw: 0, lh: 0, transform: 0, scale: 1, hz: 0, rates: [] }
    property bool monWanted: false // monitor() позвали раньше, чем пришёл ответ hyprctl
    property bool driving: false   // мониторы ставит этот процесс (monitor() звал shell.qml); лок только читает
    Process {
        id: monProc
        running: true
        command: ["hyprctl", "monitors", "all", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                const all = JSON.parse(text);
                const f = all.find(m => /^(eDP|LVDS|DSI)/.test(m.name)) ?? all.find(m => !m.disabled);
                root.first = f ? f.model.trim() || f.name : "";
                root.mons = all.filter(m => !m.disabled && m.mirrorOf === "none").map(m => {
                    const rates = [...new Set(m.availableModes.map(s => /(\d+)x(\d+)@([\d.]+)/.exec(s))
                        .filter(r => r && +r[1] === m.width && +r[2] === m.height).map(r => Math.round(+r[3])))].sort((a, b) => a - b);
                    const t = m.transform % 2, lw = Math.round(m.width / m.scale), lh = Math.round(m.height / m.scale);
                    return { name: m.name, model: m.model.trim(), desc: m.description, w: m.width, h: m.height, x: m.x, y: m.y, lw: t ? lh : lw, lh: t ? lw : lh,
                             transform: m.transform, scale: m.scale, hz: Math.round(m.refreshRate), rates: rates.length ? rates : [Math.round(m.refreshRate)] };
                });
                if (root.monWanted) root.monitor();
                else root.settle();
            }
        }
    }
    // auto — масштаб выбирает hypr; какой вышел, узнаём, перечитав мониторы
    Timer { id: monReread; interval: 500; onTriggered: monProc.running = true }
    // чем экран записан в outs: моделью — это сам монитор, а не порт (в тот же HDMI воткнули проектор — он не возьмёт место и
    // герцы домашнего; домашний в другом порту — со своими); два одинаковых или без модели — именем порта. Как Theme.sid
    function key(m) { return m.model && mons.filter(x => x.model === m.model).length === 1 ? m.model : m.name; }
    // своё у экрана; по имени — запись двойника, оставшегося одним (ключ стал моделью)
    function out(m) { return store.outs[key(m)] ?? store.outs[m.name]; }
    // что выбрано у экрана: scale (0 — auto) и refresh
    function want(m) {
        if (m.name === mon.name) return { scale: store.monScale, refresh: refreshHz };
        const o = out(m);
        return { scale: o?.scale ?? m.scale, refresh: o?.refresh ?? m.hz };
    }
    // правило hypr для экрана. Оно заменяет правило из конфига целиком — режим (текущее разрешение) и поворот несём как есть.
    // Внешние встают по pos от главного, главный тогда в 0x0: на auto hypr поставил бы его правее явных. Выход — как key():
    // desc: монитора, а не порт — правило живёт в hypr до reload, и проектор в том же порту взял бы место и режим этого
    // ponytail: vrr, 10 бит и hdr из user.lua правило шелла снимает; понадобятся — нести из hyprctl, как transform
    function rule(m) {
        const own = m.name === mon.name, w = want(m), pos = out(m)?.pos;
        const at = own ? (mons.some(x => x.name !== m.name && out(x)?.pos) ? "0x0" : "auto") : pos ? `${pos[0]}x${pos[1]}` : "auto";
        const output = key(m) !== m.name && m.desc ? `desc:${m.desc}` : m.name;
        return `hl.monitor({ output = ${JSON.stringify(output)}, mode = "${m.w}x${m.h}@${own ? hz : w.refresh}", position = "${at}", `
             + `scale = ${w.scale || '"auto"'}, transform = ${m.transform} })`;
    }
    // главный и внешние из outs — одним eval, главный первым: остальные встают от него. fresh — сперва перечитать (подключили
    // экран): пачка screensChanged схлопывается в одно чтение через 500 мс, и ответ уже с новым экраном. Зовёт только shell.qml
    function monitor(fresh) {
        driving = true;
        if (fresh || !mons.length) {
            monWanted = true;
            if (fresh) monReread.restart();
            return;
        }
        monWanted = false;
        if (!store.main && first) store.main = first;
        const ms = mons.filter(m => m.name === mon.name || out(m)).sort((a, b) => (b.name === mon.name) - (a.name === mon.name));
        if (ms.length) hypr(ms.map(rule).join("\n"));
        monReread.restart();
    }
    // prefs → display: scale (0 — auto) или refresh экрана name. Главному — monScale и refresh, внешнему — outs (place). Масштаб
    // меняет размер — край к соседу поправит settle после чтения
    function set(name, k, v) {
        const m = mons.find(x => x.name === name);
        if (!m) return;
        if (m.name !== mon.name) return place(name, m.x, m.y, { [k]: v });
        store[k === "scale" ? "monScale" : "refresh"] = v;
        monitor();
    }
    // экран name — в x, y (логические px hypr), extra — его поля в outs. Все внешние прибиваются явными pos от главного там, где
    // стоят: правило без позиции hypr поставил бы на auto, и соседи съехали бы
    function place(name, x, y, extra) {
        const b = name === mon.name ? { x, y } : mon, o = Object.assign({}, store.outs);
        for (const m of mons) {
            if (m.name === mon.name) continue;
            const p = m.name === name ? { x, y } : m;
            // запись по порту не стираем: вернётся двойник — экран снова ищется по порту
            o[key(m)] = Object.assign({}, out(m), m.name === name ? extra : null, { pos: [p.x - b.x, p.y - b.y] });
        }
        store.outs = o;
        monitor();
    }
    // prefs → display «reset»: забыть места, масштаб и герцы внешних — снова как в конфиге hypr (user.lua). Правила шелла живут
    // в hypr до перечитывания конфига — его и просим; остальное вернёт configreloaded (shell.qml)
    function forget() {
        store.outs = {};
        Quickshell.execDetached(["hyprctl", "reload"]);
    }

    function hits(a, b) { return a.x < b.x + b.w && b.x < a.x + a.w && a.y < b.y + b.h && b.y < a.y + a.h; }
    // куда встанет экран r ({ x, y, w, h }, логические px hypr), если бросить его так: вплотную к стороне соседа, без нахлёста,
    // общий край — не меньше четверти меньшего из двух; вдоль края — где бросили, но липнет к краям и центру соседа ближе near.
    // Из всех таких мест — ближайшее; нет ни одного — null
    function dock(r, others, near) {
        const stick = (v, lo, hi, to) => {
            v = Math.max(lo, Math.min(hi, v));
            return to.find(t => Math.abs(t - v) < near) ?? v;
        };
        let best = null, bd = Infinity;
        for (const o of others) {
            const kx = Math.min(r.w, o.w) / 4, ky = Math.min(r.h, o.h) / 4;
            const x = stick(r.x, o.x - r.w + kx, o.x + o.w - kx, [o.x, o.x + o.w - r.w, o.x + (o.w - r.w) / 2]);
            const y = stick(r.y, o.y - r.h + ky, o.y + o.h - ky, [o.y, o.y + o.h - r.h, o.y + (o.h - r.h) / 2]);
            for (const c of [{ x: o.x - r.w, y }, { x: o.x + o.w, y }, { x, y: o.y - r.h }, { x, y: o.y + o.h }]) {
                const p = { x: Math.round(c.x), y: Math.round(c.y), w: r.w, h: r.h }, d = Math.hypot(p.x - r.x, p.y - r.y);
                if (d < bd && !others.some(q => hits(p, q))) {
                    best = p;
                    bd = d;
                }
            }
        }
        return best;
    }
    // внешний с явным pos налез на соседа или повис в воздухе (сменился масштаб, вернулся экран, соседа утащили) — к ближайшему
    // свободному краю, по одному за чтение. Уже просили туда же, а hypr не поставил — не настаиваем, иначе круг каждые полсекунды.
    // Допуск 2 px — округление логических размеров
    function settle() {
        if (!driving || mons.length < 2) return;
        const box = m => ({ x: m.x, y: m.y, w: m.lw, h: m.lh }), near = (a, b) => Math.abs(a - b) <= 2;
        const touch = (a, b) => (near(a.x + a.w, b.x) || near(b.x + b.w, a.x)) && a.y < b.y + b.h && b.y < a.y + a.h
                             || (near(a.y + a.h, b.y) || near(b.y + b.h, a.y)) && a.x < b.x + b.w && b.x < a.x + a.w;
        for (const m of mons) {
            const pos = out(m)?.pos;
            if (m.name === mon.name || !pos) continue;
            const r = box(m), rest = mons.filter(x => x !== m).map(box);
            if (!rest.some(o => hits({ x: r.x + 2, y: r.y + 2, w: r.w - 4, h: r.h - 4 }, o)) && rest.some(o => touch(r, o))) continue;
            const d = dock(r, rest, 0);
            if (d && (d.x - mon.x !== pos[0] || d.y - mon.y !== pos[1])) return place(m.name, d.x, d.y);
        }
    }
    readonly property var rates: mon.rates.length ? mon.rates : [60, 120]
    readonly property int refreshHz: store.refresh ? rates.reduce((a, b) => Math.abs(b - store.refresh) < Math.abs(a - store.refresh) ? b : a) : rates[rates.length - 1]
    readonly property real scale: store.monScale || mon.scale || 1 // что стоит на деле, и при auto
    readonly property var scales: ["auto", "1", "1.25", "1.5", "2"]
    function windows() {
        const s = store;
        hypr(`hl.config({ general = { gaps_in = ${s.gapsIn}, gaps_out = ${s.gapsOut}, border_size = ${s.border} }, `
           + `decoration = { rounding = ${s.rounding}, blur = { enabled = ${blurOn} }, shadow = { enabled = ${shadowOn} } } })`);
    }
    // ponytail: только вкл/выкл; slam/snap — переопределять кривые из animations.lua
    function motion() { hypr(`hl.config({ animations = { enabled = ${moving} } })`); }
    readonly property var switches: [["alt+shift", "grp:alt_shift_toggle"], ["caps", "grp:caps_toggle"], ["ctrl+shift", "grp:ctrl_shift_toggle"]]
    function input() {
        const s = store;
        hypr(`hl.config({ input = { kb_options = "${switches[s.kbSwitch]?.[1] ?? switches[0][1]}", repeat_delay = ${s.repeatDelay}, repeat_rate = ${s.repeatRate}, `
           + `sensitivity = ${s.sens / 100}, accel_profile = "${s.flat ? "flat" : "adaptive"}", touchpad = { natural_scroll = ${s.natural}, `
           + `tap_to_click = ${s.tap}, disable_while_typing = ${s.typingOff}, scroll_factor = ${s.scroll / 100} } } })`);
    }
    // гибернация есть не везде (нужен swap под resume, zram не годится) — спрашиваем logind. Нет — обычный сон, пункты
    // гибернации прячутся. Ответ пришёл после idle() — переписать конфиг (лок idle() не зовёт, его это не касается)
    property bool canHibernate: false
    property bool idleDone: false
    readonly property bool hibernateOn: store.hibernate && canHibernate
    onCanHibernateChanged: if (idleDone) idle()
    Process {
        running: true
        command: ["busctl", "call", "org.freedesktop.login1", "/org/freedesktop/login1", "org.freedesktop.login1.Manager", "CanSuspendThenHibernate"]
        stdout: StdioCollector { onStreamFinished: root.canHibernate = text.includes('"yes"') }
    }
    // hypridle конфиг на лету не перечитывает: пишем свой и перезапускаем. Тот же текст и hypridle жив — не трогаем,
    // чтобы перезагрузка шелла не сбрасывала счётчик простоя. inhibit_sleep = 3 — сон ждёт, пока лок встанет (сам hypridle
    // так ждёт только hyprlock): иначе лок засыпает недоподнятым, а на пробуждении мониторы моргают — монитор, пропавший
    // в первые ~0.5 с жизни лока, роняет qs (#5)
    function idle() {
        idleDone = true;
        const s = store, dpms = a => `hyprctl dispatch 'hl.dsp.dpms({action = "${a}"})'`;
        // Carto fork: on resume, swap the lock client for a brand new one instead
        // of trusting the one that went through the suspend. A Qt client that
        // came back from s2idle can be drawn but dead - the lockscreen is on
        // screen, keyboard and pointer do nothing, and the only way out was a
        // force-restart with every open window lost. Relocking costs nothing
        // (the password has to be typed either way) and the screen never
        // unlocks across the swap: ext-session-lock keeps a session locked when
        // its client dies without unlocking. No lock up? relock just puts one up.
        const relock = "~/.config/quickshell/rice/rice relock";
        const at = (min, on, back) => min ? `\nlistener {\n    timeout = ${min * 60}\n    on-timeout = ${on}${back ? `\n    on-resume = ${back}` : ""}\n}\n` : "";
        const conf = "# demonshot: written by Rules.idle() from rules.json, do not edit by hand\n"
            + "general {\n    lock_cmd = ~/.config/quickshell/rice/rice lock\n    inhibit_sleep = 3\n"
            + `    before_sleep_cmd = loginctl lock-session\n    after_sleep_cmd = ${dpms("on")}; ${relock}\n}\n`
            + at(s.lockAfter, "loginctl lock-session") + at(s.dpmsAfter, dpms("off"), dpms("on"))
            + at(s.sleepAfter, hibernateOn ? "systemctl suspend-then-hibernate" : "systemctl suspend");
        Quickshell.execDetached(["sh", "-c", 'f="$1/hypridle.conf"; printf %s "$2" | cmp -s - "$f" && pgrep -x hypridle >/dev/null && exit; '
                                       + 'printf %s "$2" > "$f"; pkill -x hypridle; exec hypridle -c "$f"', "sh", dir, conf]);
    }
    function brightness() { Quickshell.execDetached(["brightnessctl", "-q", "set", store.brightness + "%"]); }
    function night() {
        Quickshell.execDetached(["sh", "-c", store.night ? `pkill -x hyprsunset; exec hyprsunset -t ${store.warmth}` : "pkill -x hyprsunset"]);
    }

    // палитра: Theme перекрашивается сам (биндинги на pal), здесь — то, что живёт вне шелла
    function paint() {
        const c = pal.c;
        if (store.paintHypr) {
            const h = c.map(x => x.slice(1));
            hypr(`hl.config({ general = { col = { active_border = { colors = { "rgb(${h[5]})", "rgb(${h[4]})", "rgb(${h[5]})" }, angle = 135 }, `
               + `inactive_border = "rgb(${h[2]})" } }, decoration = { shadow = { color = "rgba(${h[5]}20)" } } })`);
        }
        if (store.paintKitty) {
            kitty.setText([
                ["foreground", c[7]], ["background", c[1]], ["cursor", c[7]], ["cursor_text_color", c[1]],
                ["selection_foreground", c[7]], ["selection_background", c[3]], ["url_color", c[4]],
                ["active_border_color", c[5]], ["inactive_border_color", c[2]],
                ["active_tab_foreground", c[7]], ["active_tab_background", c[5]],
                ["inactive_tab_foreground", c[6]], ["inactive_tab_background", c[1]], ["tab_bar_background", c[0]]
            ].map(([k, v]) => `${k} ${v}`).join("\n") + "\n");
            Quickshell.execDetached(["pkill", "-USR1", "-x", "kitty"]);
        }
    }

    // режимы питания, как в caelestia: профиль power-profiles-daemon. ultra сверху — 60 Гц, без анимаций, blur и теней,
    // поверх своих настроек, не трогая их: вышел — вернулись. 0 ultra · 1 saver · 2 balanced · 3 performance.
    // Окна (blur, тени) применяет вызвавший: demonshot — windows(), glyph — Theme.apply() (windows() снял бы его скругление)
    readonly property var modes: [
        { name: "ultra", short: "ULT", what: `power saver · ${rates[0]} hz · still` },
        { name: "saver", short: "ECO", what: "power saver" },
        { name: "balanced", short: "BAL", what: "balanced" },
        { name: "performance", short: "MAX", what: "performance" }
    ]
    readonly property int mode: store.ultra ? 0 : PowerProfiles.profile + 1
    readonly property int modeCount: PowerProfiles.hasPerformanceProfile ? 4 : 3
    function setMode(i) {
        i = Math.max(0, Math.min(modeCount - 1, i));
        const hz0 = hz, moving0 = moving;
        store.ultra = i === 0;
        PowerProfiles.profile = i === 0 ? PowerProfile.PowerSaver : i - 1;
        // монитор — только встроенный и если герцы правда другие: перенастройка вывода мигает экраном и сбрасывает наведение
        // (панели гаснут)
        if (hz !== hz0 && mon.name) {
            hypr(rule(mon));
            monReread.restart();
        }
        if (moving !== moving0) motion();
    }
    // что стоит на деле: ultra перекрывает настройки — самые низкие герцы экрана, иначе ближайшие к выбранным
    readonly property int hz: store.ultra ? rates[0] : refreshHz
    readonly property bool moving: store.motion && !store.ultra && !store.game
    readonly property bool blurOn: store.blur && !store.ultra && !store.game
    readonly property bool shadowOn: store.shadow && !store.ultra && !store.game

    // ---- Extensions (Carto fork) --------------------------------------------
    // Everything below is gated on store.ext. Each applier ALWAYS emits a value
    // for every key it owns — the upstream default when ext is off — so turning
    // Extensions off restores the shipped look instead of merely ceasing to
    // change it.

    readonly property bool extOn: store.ext

    // Workspace transition. `style` is hyprland's animation style string.
    readonly property var wsStyles: [
        { name: "slide",      style: "slide",            axis: "horizontal", what: "push sideways · swipe left/right" },
        { name: "slide up",   style: "slidevert",        axis: "vertical",   what: "push vertically · swipe up/down" },
        { name: "fade",       style: "fade",             axis: "",           what: "cross-dissolve · swipe unchanged" },
        { name: "slidefade",  style: "slidefade 20%",    axis: "horizontal", what: "push and dissolve · swipe left/right" },
        { name: "none",       style: "",                 axis: "",           what: "cut, no transition" }
    ]

    // Named curves. Upstream's own feel is first, so index 0 changes nothing.
    readonly property var curves: [
        { name: "glyph",  pts: [0.05, 0.9, 0.1, 1.05],  what: "as shipped" },
        { name: "snap",   pts: [0.15, 0, 0.1, 1],       what: "fast out, hard stop" },
        { name: "glide",  pts: [0.25, 1, 0.5, 1],       what: "long settle" },
        { name: "linear", pts: [0, 0, 1, 1],            what: "no easing" },
        { name: "spring", pts: [0.3, 1.3, 0.3, 1],      what: "overshoot" }
    ]

    // One-tap feels. Each sets the curve, the speed and the workspace
    // transition together — the three only read well in combination, and
    // tuning them one at a time is how you end up with something ugly.
    readonly property var animPresets: [
        { name: "glyph",  curve: 0, speed: 100, ws: 0, what: "as shipped" },
        { name: "smooth", curve: 2, speed: 70,  ws: 3, what: "long settle, push and dissolve" },
        { name: "silk",   curve: 2, speed: 45,  ws: 2, what: "slowest, pure cross-dissolve" },
        { name: "snappy", curve: 1, speed: 165, ws: 0, what: "fast out, hard stop" },
        { name: "instant", curve: 3, speed: 300, ws: 4, what: "no easing, workspaces cut" }
    ]

    // Which preset the current values correspond to, or -1 when they have been
    // tuned by hand. Read Rules.rev alongside this so bindings re-evaluate.
    function presetIndex() {
        for (let i = 0; i < animPresets.length; i++) {
            const p = animPresets[i];
            if (store.animCurve === p.curve && store.animSpeed === p.speed && store.wsStyle === p.ws) return i;
        }
        return -1;
    }

    function applyPreset(i) {
        const p = animPresets[i];
        if (!p) return;
        store.animCurve = p.curve;
        store.animSpeed = p.speed;
        store.wsStyle = p.ws;
        anim();                 // also re-points the swipe axis
    }

    // Animations: curve, speed and the workspace transition.
    function anim() {
        if (!moving) return;              // motion off / ultra / game: nothing to shape
        const s = store;
        if (!s.ext) {
            hypr(`hl.curve("carto", { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.05} } })`);
            hypr(`hl.animation({ leaf = "workspaces", enabled = true, speed = 3, bezier = "carto", style = "slide" })`);
            return;
        }
        const c = curves[s.animCurve] ?? curves[0];
        const w = wsStyles[s.wsStyle] ?? wsStyles[0];
        hypr(`hl.curve("carto", { type = "bezier", points = { {${c.pts[0]}, ${c.pts[1]}}, {${c.pts[2]}, ${c.pts[3]}} } })`);
        // speed is a divisor in hyprland: higher number = slower. 100% -> 3.
        const sp = Math.max(1, Math.round(3 * 100 / Math.max(10, s.animSpeed)));
        if (w.style === "") {
            hypr(`hl.animation({ leaf = "workspaces", enabled = false })`);
        } else {
            hypr(`hl.animation({ leaf = "workspaces", enabled = true, speed = ${sp}, bezier = "carto", style = "${w.style}" })`);
        }
        hypr(`hl.animation({ leaf = "windows", enabled = true, speed = ${sp}, bezier = "carto" })`);
        swipe(false);
    }

    // ---- Defaults and reset ---------------------------------------------------
    // One source of truth for every knob this fork added, so a reset button can
    // put a group back without hunting through the adapter. These match the
    // values in variables.lua, i.e. the rice as upstream ships it.
    readonly property var extDefaults: ({
        decor: {
            borderMode: 0, gradAngle: 135, borderActive: "#F2F2F2", borderInactive: "#2A2A2A",
            roundPower: 2, blurSize: 8, blurPasses: 2, blurXray: false, blurVibrancy: 17,
            blurPopups: true, shadowRange: 10, shadowPower: 4,
            opacityActive: 100, opacityInactive: 100, dimInactive: 0, gapsWs: 15
        },
        motion: { animSpeed: 100, wsStyle: 0, animCurve: 0 },
        // WINDOWS section, upstream values from variables.lua
        windows: { gapsIn: 6, gapsOut: 14, border: 2, blur: true, shadow: true, motion: true },
        gtk: { gtkMode: 0 }
    })

    // Bumped on every store change. `dirty` bindings read it so they re-run:
    // QML cannot track the dynamic store[k] lookups inside extDirty().
    property int rev: 0

    // Is this group away from the shipped values?
    function extDirty(group) {
        const d = extDefaults[group];
        if (!d) return false;
        for (const k in d) if (store[k] !== d[k]) return true;
        return false;
    }

    // Put one group back to the shipped values and re-apply it.
    function resetExt(group) {
        const d = extDefaults[group];
        if (!d) return;
        for (const k in d) store[k] = d[k];
        if (group === "gtk") { gtk(); return; }
        if (group === "motion") { anim(); return; }
        Theme.apply();                      // decor + windows both live here
        if (group === "windows") motion();
    }

    function resetExtAll() {
        for (const g in extDefaults) {
            const d = extDefaults[g];
            for (const k in d) store[k] = d[k];
        }
        Theme.apply(); anim(); motion(); gtk();
    }

    // ---- Touchpad swipe axis --------------------------------------------------
    // The workspace swipe has to agree with the workspace animation: sliding
    // sideways while swiping up/down feels broken. hl.gesture cannot be undone
    // through `hyprctl eval` (it only ever adds), so the axis is written to a
    // state file that gestures.lua reads, and the config is reloaded. A reload
    // drops everything we pushed through eval, so the shell re-applies after.
    FileView { id: swipeFile; path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/rice/ws-swipe"; printErrors: false }

    readonly property string wantSwipe: {
        if (!store.ext) return "vertical";                  // glyph's own
        const w = wsStyles[store.wsStyle] ?? wsStyles[0];
        return w.axis === "" ? store.swipeAxis : w.axis;    // fade/none: leave it
    }

    function swipe(force) {
        const want = wantSwipe;
        if (!force && want === store.swipeAxis) return;
        store.swipeAxis = want;
        swipeFile.setText(want + "\n");
        // reload picks the axis up, then put our live settings back
        Quickshell.execDetached(["hyprctl", "reload"]);
        reapply.restart();
    }

    Timer {
        id: reapply
        interval: 600
        onTriggered: { Theme.apply(); anim(); input(); }
    }

    // ---- GTK 2/3/4 ------------------------------------------------------------
    // Modes: 0 off · 1 mono + accent (the Nothing look) · 2 from the wallpaper
    // · 3 straight from the active palette. The files are plain overrides that
    // sit on top of adw-gtk3; Carto writes the same three files, so whichever
    // rice started last owns them.
    readonly property string cfgHome: Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")
    FileView { id: gtk3;    path: cfgHome + "/gtk-3.0/gtk.css";      printErrors: false }
    FileView { id: gtk4;    path: cfgHome + "/gtk-4.0/gtk.css";      printErrors: false }
    FileView { id: gtk3ini; path: cfgHome + "/gtk-3.0/settings.ini"; printErrors: false }
    FileView { id: gtk4ini; path: cfgHome + "/gtk-4.0/settings.ini"; printErrors: false }
    FileView { id: gtk2;    path: Quickshell.env("HOME") + "/.gtkrc-2.0"; printErrors: false }
    FileView { id: qt6ct;   path: cfgHome + "/qt6ct/colors/matugen.conf"; printErrors: false }
    FileView { id: qt5ct;   path: cfgHome + "/qt5ct/colors/matugen.conf"; printErrors: false }

    readonly property var gtkModes: [
        { name: "off",       what: "light/dark only, adw-gtk3 colours" },
        { name: "mono",      what: "greys + one accent" },
        { name: "wallpaper", what: "tones from the wallpaper" },
        { name: "palette",   what: "the active palette" },
        { name: "rewaita",   what: "Rewaita owns the colours; light/dark only" }
    ]

    function gtkColours() {
        const c = pal.c;
        const base = { bg: c[0], base: c[1], card: c[2], line: c[3], mute: c[4], dim: c[5], fg: c[7], warn: pal.red };
        if (store.gtkMode === 2 && Theme.tones && Theme.tones.length) {
            const t = Theme.tones;
            return Object.assign(base, { sel: t[Math.min(Theme.state.paintAt ?? 0, t.length - 1)] });
        }
        return Object.assign(base, { sel: pal.accent });
    }

    // Light/dark ALWAYS follows Theme.light; gtkMode only decides whether our
    // own colours go on top of adw-gtk3. Carto writes the same files, so
    // whichever rice started last owns them.
    function gtk() {
        if (!store.ext) return;            // off: carto / the system owns these
        const k = gtkColours();
        const lightOn = Theme.light;
        const themeName = lightOn ? "adw-gtk3" : "adw-gtk3-dark";
        const head = "/* glyph: written by Rules.gtk(), do not edit by hand */\n";

        const ini = "# glyph: written by Rules.gtk(), do not edit by hand\n[Settings]\n"
            + "gtk-theme-name=" + themeName + "\n"
            + "gtk-application-prefer-dark-theme=" + (lightOn ? 0 : 1) + "\n";
        gtk3ini.setText(ini);
        gtk4ini.setText(ini);

        // rewaita: its gtk.css (@import rewaita.css) stays; it re-themes on the
        // color-scheme switch below, so only the scheme is ours to set.
        const rewaita = store.gtkMode === 4;
        let css = head;
        if (rewaita) {
        } else if (store.gtkMode > 0) {
            const defs = [
                ["theme_bg_color", k.bg], ["theme_base_color", k.base], ["theme_fg_color", k.fg],
                ["theme_text_color", k.fg], ["theme_selected_bg_color", k.sel], ["theme_selected_fg_color", k.bg],
                ["insensitive_fg_color", k.dim], ["borders", k.line], ["card_bg_color", k.card],
                ["window_bg_color", k.bg], ["window_fg_color", k.fg], ["view_bg_color", k.base], ["view_fg_color", k.fg],
                ["headerbar_bg_color", k.card], ["headerbar_fg_color", k.fg],
                ["popover_bg_color", k.card], ["popover_fg_color", k.fg],
                ["accent_bg_color", k.sel], ["accent_fg_color", k.bg], ["accent_color", k.sel],
                ["destructive_bg_color", k.warn], ["warning_bg_color", k.warn], ["error_bg_color", k.warn]
            ];
            css += defs.map(([n, v]) => "@define-color " + n + " " + v + ";").join("\n")
                + "\n\nwindow, .background { background-color: " + k.bg + "; color: " + k.fg + "; }\n"
                + "headerbar, .titlebar { background-color: " + k.card + "; color: " + k.fg + "; }\n"
                + "popover > contents, .card { background-color: " + k.card + "; }\n";
        } else {
            css += "/* colours: off - adw-gtk3 supplies them */\n";
        }
        if (!rewaita) { gtk3.setText(css); gtk4.setText(css); }

        gtk2.setText("# glyph: written by Rules.gtk(), do not edit by hand\n"
            + "gtk-theme-name = \"" + themeName + "\"\n");

        // Qt, same 21-slot palette carto writes for qt5ct/qt6ct
        if (store.gtkMode > 0 && !rewaita) {
            const act = [k.fg, k.bg, k.fg, k.dim, k.mute, k.dim, k.fg, k.fg, k.fg, k.base, k.base, k.line,
                         k.sel, k.bg, k.sel, k.sel, k.bg, k.base, k.card, k.fg, k.mute].join(", ");
            const dis = [k.mute, k.bg, k.fg, k.dim, k.mute, k.dim, k.mute, k.fg, k.mute, k.base, k.base, k.line,
                         k.sel, k.bg, k.sel, k.sel, k.bg, k.base, k.card, k.mute, k.mute].join(", ");
            const conf = "[ColorScheme]\nactive_colors=" + act + "\ndisabled_colors=" + dis + "\ninactive_colors=" + act + "\n";
            qt6ct.setText(conf);
            qt5ct.setText(conf);
        }

        // GTK re-reads only on a theme change; the portal tells apps the scheme.
        Quickshell.execDetached(["sh", "-c",
            "g=org.gnome.desktop.interface; "
            + "gsettings set $g color-scheme '" + (lightOn ? "prefer-light" : "prefer-dark") + "'; "
            + "gsettings set $g gtk-theme Adwaita; gsettings set $g gtk-theme '" + themeName + "'"]);
    }

    // Follow the light/dark switch and palette changes without being asked.
    Timer { id: gtkSoon; interval: 250; onTriggered: root.gtk() }
    Connections {
        target: Theme
        function onLightChanged() { gtkSoon.restart(); }
        function onPalChanged() { gtkSoon.restart(); }
    }

    // старт шелла: всё, кроме яркости (её крутят клавиши и OSD, перетирать на каждом запуске нельзя)
    function applyAll() {
        monitor(); windows(); motion(); night(); paint(); input(); idle(); anim(); gtk(); swipe(false);
    }
}
