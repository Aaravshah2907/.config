const fs = require("fs");

const KARABINER_PATH = "/Users/aaravshah2975/.config/karabiner/karabiner.json";
const orig = JSON.parse(fs.readFileSync(KARABINER_PATH, "utf8"));

const preservedRuleDescs = [
  "Toggle AeroSpace (Option + ')",
  "Keybee device-specific mappings",
  "Application key shortcuts for toggle apps",
];

const seenDescs = new Set();
const preservedRules = orig.profiles[0].complex_modifications.rules.filter(
  (r) => {
    if (
      preservedRuleDescs.includes(r.description) &&
      !seenDescs.has(r.description)
    ) {
      seenDescs.add(r.description);
      return true;
    }
    return false;
  },
);

const ALL_SUBLAYERS = ["v", "t", "w", "m", "c", "app"];
const SKETCHYBAR_BIN = "/opt/homebrew/bin/sketchybar";
const AEROSPACE_BIN = "/opt/homebrew/bin/aerospace";
const MEDIA_SCRIPT =
  "/Users/aaravshah2975/.config/sketchybar/plugins/media_control.sh";
const CHEATSHEET_SCRIPT =
  "/Users/aaravshah2975/.config/cheatsheet/show-cheatsheet.sh";

const HYPER_BACKEND_MODS = [
  "left_control",
  "left_option",
  "left_shift",
  "left_command",
];

function resetAllVariables() {
  return [
    { set_variable: { name: "hyper_mode", value: 0 } },
    ...ALL_SUBLAYERS.map((sub) => ({
      set_variable: { name: "hyper_sublayer_" + sub, value: 0 },
    })),
    {
      shell_command: `${SKETCHYBAR_BIN} --trigger hyper_mode_change HYPER=OFF --trigger hyper_sublayer_change SUBLAYER=OFF`,
    },
  ];
}

function buildToList(action, persistent, isExitAction = false) {
  const toList = [];
  if (action.shell_command) {
    let cmd = action.shell_command;
    if (!persistent || isExitAction) {
      cmd += ` ; ${SKETCHYBAR_BIN} --trigger hyper_sublayer_change SUBLAYER=OFF`;
    }
    toList.push({ shell_command: cmd });
  } else if (action.key_code) {
    const toObj = { key_code: action.key_code };
    if (action.modifiers) toObj.modifiers = action.modifiers;
    toList.push(toObj);
    if (!persistent || isExitAction) {
      toList.push({
        shell_command: `${SKETCHYBAR_BIN} --trigger hyper_sublayer_change SUBLAYER=OFF`,
      });
    }
  } else if (isExitAction) {
    toList.push({
      shell_command: `${SKETCHYBAR_BIN} --trigger hyper_sublayer_change SUBLAYER=OFF`,
    });
  }
  return toList;
}

// Helper for sublayer actions (supports app-conditioned arrays or single action objects)
function createSublayer(
  leaderKey,
  sublayerName,
  label,
  description,
  mappings,
  persistent = false,
) {
  const manipulators = [];

  for (const [key, entry] of Object.entries(mappings)) {
    const variants = Array.isArray(entry) ? entry : [entry];
    for (const action of variants) {
      const conditions = [
        {
          type: "variable_if",
          name: "hyper_sublayer_" + sublayerName,
          value: 1,
        },
      ];
      if (action.conditions) {
        conditions.push(...action.conditions);
      }

      const fromObj = {
        key_code: key,
        modifiers: action.from_modifiers || { optional: ["any"] },
      };

      const toList = buildToList(action, persistent, action.exit === true);

      if (!persistent || action.exit === true) {
        toList.push({
          set_variable: { name: "hyper_sublayer_" + sublayerName, value: 0 },
        });
      }

      manipulators.push({
        type: "basic",
        conditions,
        from: fromObj,
        to: toList,
      });
    }
  }

  // Leader key manipulator (from hyper_mode == 1 -> enter sublayer & unlatch hyper_mode)
  const leaderTo = [
    { set_variable: { name: "hyper_mode", value: 0 } },
    { set_variable: { name: "hyper_sublayer_" + sublayerName, value: 1 } },
    ...ALL_SUBLAYERS.filter((o) => o !== sublayerName).map((o) => ({
      set_variable: { name: "hyper_sublayer_" + o, value: 0 },
    })),
    {
      shell_command: `${SKETCHYBAR_BIN} --trigger hyper_mode_change HYPER=OFF --trigger hyper_sublayer_change SUBLAYER=${label}`,
    },
  ];

  manipulators.push({
    type: "basic",
    conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
    from: { key_code: leaderKey, modifiers: { optional: ["any"] } },
    to: leaderTo,
  });

  return { description, manipulators };
}

// 1. Exit Hyper or any Sublayer via Escape or Caps Lock
const exitHyperOrSublayers = {
  description: "Exit Hyper or Sublayer Mode via Escape or Caps Lock",
  manipulators: [
    // Exit from hyper_mode via Escape or Caps Lock
    ...["escape", "caps_lock"].map((k) => ({
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: k, modifiers: { optional: ["any"] } },
      to: resetAllVariables(),
    })),
    // Exit from any active sublayer via Escape or Caps Lock
    ...ALL_SUBLAYERS.flatMap((s) =>
      ["escape", "caps_lock"].map((k) => ({
        type: "basic",
        conditions: [
          { type: "variable_if", name: "hyper_sublayer_" + s, value: 1 },
        ],
        from: { key_code: k, modifiers: { optional: ["any"] } },
        to: resetAllVariables(),
      })),
    ),
  ],
};

// 2. Dual-Role Caps Lock: Tap (<150ms) = Caps Lock | Hold (>=150ms) or Chord = Latched Hyper
const hyperSources = [
  {
    description:
      "Hyper Key: Caps Lock (Tap = Caps, Hold 150ms / Chord = Latched Hyper)",
    manipulators: [
      {
        type: "basic",
        conditions: [
          { type: "variable_if", name: "hyper_mode", value: 0 },
          ...ALL_SUBLAYERS.map((s) => ({
            type: "variable_if",
            name: "hyper_sublayer_" + s,
            value: 0,
          })),
        ],
        from: {
          key_code: "caps_lock",
          modifiers: { optional: ["any"] },
        },
        parameters: {
          "basic.to_if_alone_timeout_milliseconds": 150,
          "basic.to_if_held_down_threshold_milliseconds": 150,
        },
        to: [{ set_variable: { name: "hyper_mode", value: 1 } }],
        to_if_held_down: [
          {
            shell_command: `${SKETCHYBAR_BIN} --trigger hyper_mode_change HYPER=ON`,
          },
        ],
        to_if_alone: [
          { set_variable: { name: "hyper_mode", value: 0 } },
          { key_code: "caps_lock" },
        ],
      },
    ],
  },
];

// 3. Persistent Sublayer V: Sticky Vim Motions & Editing
const sublayerV = createSublayer(
  "v",
  "v",
  "VIM",
  "Hyper Sublayer V (Sticky Vim Motions)",
  {
    h: [
      {
        from_modifiers: { mandatory: ["shift"], optional: ["caps_lock"] },
        key_code: "left_arrow",
        modifiers: ["left_shift"],
      },
      { key_code: "left_arrow" },
    ],
    j: [
      {
        from_modifiers: { mandatory: ["shift"], optional: ["caps_lock"] },
        key_code: "down_arrow",
        modifiers: ["left_shift"],
      },
      { key_code: "down_arrow" },
    ],
    k: [
      {
        from_modifiers: { mandatory: ["shift"], optional: ["caps_lock"] },
        key_code: "up_arrow",
        modifiers: ["left_shift"],
      },
      { key_code: "up_arrow" },
    ],
    l: [
      {
        from_modifiers: { mandatory: ["shift"], optional: ["caps_lock"] },
        key_code: "right_arrow",
        modifiers: ["left_shift"],
      },
      { key_code: "right_arrow" },
    ],
    w: [
      {
        from_modifiers: { mandatory: ["shift"], optional: ["caps_lock"] },
        key_code: "right_arrow",
        modifiers: ["left_option", "left_shift"],
      },
      { key_code: "right_arrow", modifiers: ["left_option"] },
    ],
    b: [
      {
        from_modifiers: { mandatory: ["shift"], optional: ["caps_lock"] },
        key_code: "left_arrow",
        modifiers: ["left_option", "left_shift"],
      },
      { key_code: "left_arrow", modifiers: ["left_option"] },
    ],
    e: { key_code: "right_arrow", modifiers: ["left_option"] },
    0: { key_code: "left_arrow", modifiers: ["left_command"] },
    4: [
      {
        from_modifiers: { mandatory: ["shift"], optional: ["caps_lock"] },
        key_code: "right_arrow",
        modifiers: ["left_command"],
      },
      { key_code: "right_arrow", modifiers: ["left_command"] },
    ],
    g: [
      {
        from_modifiers: { mandatory: ["shift"], optional: ["caps_lock"] },
        key_code: "down_arrow",
        modifiers: ["left_command"],
      },
      { key_code: "up_arrow", modifiers: ["left_command"] },
    ],
    x: { key_code: "delete_forward" },
    d: [
      {
        from_modifiers: { mandatory: ["shift"], optional: ["caps_lock"] },
        key_code: "k",
        modifiers: ["left_control"],
      },
      { key_code: "delete_or_backspace", modifiers: ["left_option"] },
    ],
    y: { key_code: "c", modifiers: ["left_command"] },
    p: { key_code: "v", modifiers: ["left_command"] },
    u: { key_code: "z", modifiers: ["left_command"] },
    r: [
      {
        from_modifiers: { mandatory: ["control"], optional: ["any"] },
        key_code: "z",
        modifiers: ["left_command", "left_shift"],
      },
      { key_code: "vk_none" },
    ],
    slash: { shell_command: CHEATSHEET_SCRIPT, exit: true },
    i: { exit: true },
    // Swallow unmapped keys in Vim sublayer so stray letters don't type into prompts
    ...Object.fromEntries(
      "acfmnoqstvz12356789".split("").map((k) => [k, { key_code: "vk_none" }]),
    ),
  },
  true,
);

// 4. Persistent Sublayer T: Tabs & Browser Navigation
const sublayerT = createSublayer(
  "t",
  "t",
  "TABS",
  "Hyper Sublayer T (Tabs Navigation)",
  {
    h: { key_code: "left_arrow", modifiers: ["left_command", "left_option"] },
    l: { key_code: "right_arrow", modifiers: ["left_command", "left_option"] },
    w: { key_code: "w", modifiers: ["left_command"] },
    t: { key_code: "t", modifiers: ["left_command"] },
    r: { key_code: "r", modifiers: ["left_command", "left_shift"] },
    u: { key_code: "t", modifiers: ["left_command", "left_shift"] },
    d: { key_code: "i", modifiers: ["left_command", "left_option"] },
  },
  true,
);

// 5. Persistent Sublayer W: Window & AeroSpace Layout
const sublayerW = createSublayer(
  "w",
  "w",
  "WIN",
  "Hyper Sublayer W (Window & Layout)",
  {
    h: { shell_command: `${AEROSPACE_BIN} join-with left` },
    j: { shell_command: `${AEROSPACE_BIN} join-with down` },
    k: { shell_command: `${AEROSPACE_BIN} join-with up` },
    l: { shell_command: `${AEROSPACE_BIN} join-with right` },
    f: { shell_command: `${AEROSPACE_BIN} fullscreen` },
    t: { shell_command: `${AEROSPACE_BIN} layout floating tiling` },
    b: { shell_command: `${AEROSPACE_BIN} balance-sizes` },
    s: { shell_command: `${AEROSPACE_BIN} layout horizontal` },
    v: { shell_command: `${AEROSPACE_BIN} layout vertical` },
    q: { shell_command: `${AEROSPACE_BIN} close` },
    hyphen: { shell_command: `${AEROSPACE_BIN} resize smart -50` },
    equal_sign: { shell_command: `${AEROSPACE_BIN} resize smart +50` },
  },
  true,
);

// 6. Persistent Sublayer M: Media & Audio (mpd/rmpc + Spotify + VLC)
const sublayerM = createSublayer(
  "m",
  "m",
  "MEDIA",
  "Hyper Sublayer M (Media & Audio)",
  {
    spacebar: { shell_command: `${MEDIA_SCRIPT} toggle` },
    p: { shell_command: `${MEDIA_SCRIPT} toggle` },
    n: { shell_command: `${MEDIA_SCRIPT} next` },
    l: { shell_command: `${MEDIA_SCRIPT} next` },
    b: { shell_command: `${MEDIA_SCRIPT} prev` },
    h: { shell_command: `${MEDIA_SCRIPT} prev` },
    k: {
      shell_command: `osascript -e 'set volume output volume ((output volume of (get volume settings)) + 6)' && ${SKETCHYBAR_BIN} --trigger volume_change`,
    },
    equal_sign: {
      shell_command: `osascript -e 'set volume output volume ((output volume of (get volume settings)) + 6)' && ${SKETCHYBAR_BIN} --trigger volume_change`,
    },
    j: {
      shell_command: `osascript -e 'set volume output volume ((output volume of (get volume settings)) - 6)' && ${SKETCHYBAR_BIN} --trigger volume_change`,
    },
    hyphen: {
      shell_command: `osascript -e 'set volume output volume ((output volume of (get volume settings)) - 6)' && ${SKETCHYBAR_BIN} --trigger volume_change`,
    },
    m: {
      shell_command: `osascript -e 'set volume output muted not (output muted of (get volume settings))' && ${SKETCHYBAR_BIN} --trigger volume_change`,
    },
    r: { shell_command: `${MEDIA_SCRIPT} random` },
    1: { shell_command: `${MEDIA_SCRIPT} switch mpd` },
    2: { shell_command: `${MEDIA_SCRIPT} switch spotify` },
    3: { shell_command: `${MEDIA_SCRIPT} switch vlc` },
  },
  true,
);

// 7. One-Shot Sublayer C: Capture (via F13-F15 backend wires)
const sublayerC = createSublayer(
  "c",
  "c",
  "CAP",
  "Hyper Sublayer C (Capture)",
  {
    3: {
      key_code: "s",
      modifiers: ["left_command", "left_control", "left_option"],
    },
    4: {
      key_code: "a",
      modifiers: ["left_command", "left_control", "left_option"],
    },
    5: {
      key_code: "5",
      modifiers: ["left_command", "left_control", "left_option"],
    },
    h: {
      key_code: "d",
      modifiers: ["left_command", "left_control", "left_option"],
    },
    w: {
      key_code: "w",
      modifiers: ["left_command", "left_control", "left_option"],
    },
    c: {
      key_code: "c",
      modifiers: ["left_command", "left_control", "left_option"],
    },
  },
  false,
);

// 8. One-Shot App Context Sublayer (Hyper + Space — replaces Kando, frees Ctrl+Space)
const TERM_APPS = [
  "^com\\.mitchellh\\.ghostty$",
  "^com\\.googlecode\\.iterm2$",
  "^com\\.apple\\.Terminal$",
  "^org\\.alacritty$",
  "^net\\.kovidgoyal\\.kitty$",
];
const BROWSER_APPS = [
  "^com\\.helium\\.browser$",
  "^app\\.zen-browser\\.",
  "^com\\.phi\\.",
];
const CODE_APPS = [
  "^com\\.microsoft\\.VSCode$",
  "^com\\.todesktop\\.230313mzl4w4u92$",
];
const VLC_APPS = ["^org\\.videolan\\.vlc$"];
const READER_APPS = ["^com\\.apple\\.iBooksX$", "^com\\.apple\\.Preview$"];

const sublayerApp = createSublayer(
  "spacebar",
  "app",
  "APP",
  "Hyper Sublayer Space (App-Aware Context)",
  {
    // Terminal (Ghostty/iTerm)
    s: [
      {
        conditions: [
          { type: "frontmost_application_if", bundle_identifiers: TERM_APPS },
        ],
        key_code: "d",
        modifiers: ["left_command"],
      },
      {
        conditions: [
          { type: "frontmost_application_if", bundle_identifiers: VLC_APPS },
        ],
        key_code: "s",
      },
    ],
    v: [
      {
        conditions: [
          { type: "frontmost_application_if", bundle_identifiers: TERM_APPS },
        ],
        key_code: "d",
        modifiers: ["left_command", "left_shift"],
      },
    ],
    n: [
      {
        conditions: [
          { type: "frontmost_application_if", bundle_identifiers: TERM_APPS },
        ],
        key_code: "t",
        modifiers: ["left_command"],
      },
    ],
    k: [
      {
        conditions: [
          { type: "frontmost_application_if", bundle_identifiers: TERM_APPS },
        ],
        key_code: "k",
        modifiers: ["left_command"],
      },
    ],
    // Browser (Helium/Phi/Zen) + VS Code/Cursor + VLC + Reader
    u: [
      {
        conditions: [
          {
            type: "frontmost_application_if",
            bundle_identifiers: BROWSER_APPS,
          },
        ],
        key_code: "t",
        modifiers: ["left_command", "left_shift"],
      },
    ],
    r: [
      {
        conditions: [
          {
            type: "frontmost_application_if",
            bundle_identifiers: BROWSER_APPS,
          },
        ],
        key_code: "r",
        modifiers: ["left_command", "left_shift"],
      },
    ],
    p: [
      {
        conditions: [
          {
            type: "frontmost_application_if",
            bundle_identifiers: BROWSER_APPS,
          },
        ],
        key_code: "n",
        modifiers: ["left_command", "left_shift"],
      },
      {
        conditions: [
          { type: "frontmost_application_if", bundle_identifiers: CODE_APPS },
        ],
        key_code: "p",
        modifiers: ["left_command", "left_shift"],
      },
    ],
    d: [
      {
        conditions: [
          {
            type: "frontmost_application_if",
            bundle_identifiers: BROWSER_APPS,
          },
        ],
        key_code: "i",
        modifiers: ["left_command", "left_option"],
      },
    ],
    0: [
      {
        conditions: [
          {
            type: "frontmost_application_if",
            bundle_identifiers: BROWSER_APPS,
          },
        ],
        key_code: "0",
        modifiers: ["left_command"],
      },
    ],
    f: [
      {
        conditions: [
          { type: "frontmost_application_if", bundle_identifiers: CODE_APPS },
        ],
        key_code: "f",
        modifiers: ["left_option", "left_shift"],
      },
      {
        conditions: [
          { type: "frontmost_application_if", bundle_identifiers: VLC_APPS },
        ],
        key_code: "f",
      },
      {
        conditions: [
          { type: "frontmost_application_if", bundle_identifiers: READER_APPS },
        ],
        key_code: "9",
        modifiers: ["left_command"],
      },
    ],
    o: [
      {
        conditions: [
          { type: "frontmost_application_if", bundle_identifiers: CODE_APPS },
        ],
        key_code: "p",
        modifiers: ["left_command"],
      },
    ],
    g: [
      {
        conditions: [
          { type: "frontmost_application_if", bundle_identifiers: CODE_APPS },
        ],
        key_code: "f",
        modifiers: ["left_command", "left_shift"],
      },
    ],
    t: [
      {
        conditions: [
          { type: "frontmost_application_if", bundle_identifiers: CODE_APPS },
        ],
        key_code: "grave_accent_and_tilde",
        modifiers: ["left_control"],
      },
      {
        conditions: [
          { type: "frontmost_application_if", bundle_identifiers: READER_APPS },
        ],
        key_code: "t",
        modifiers: ["left_command", "left_option"],
      },
    ],
    b: [
      {
        conditions: [
          { type: "frontmost_application_if", bundle_identifiers: CODE_APPS },
        ],
        key_code: "b",
        modifiers: ["left_command"],
      },
      {
        conditions: [
          { type: "frontmost_application_if", bundle_identifiers: READER_APPS },
        ],
        key_code: "d",
        modifiers: ["left_command"],
      },
    ],
    l: [
      {
        conditions: [
          { type: "frontmost_application_if", bundle_identifiers: VLC_APPS },
        ],
        key_code: "right_arrow",
        modifiers: ["left_command", "left_option"],
      },
    ],
    h: [
      {
        conditions: [
          { type: "frontmost_application_if", bundle_identifiers: VLC_APPS },
        ],
        key_code: "left_arrow",
        modifiers: ["left_command", "left_option"],
      },
      {
        conditions: [
          { type: "frontmost_application_if", bundle_identifiers: READER_APPS },
        ],
        key_code: "h",
        modifiers: ["left_control", "left_command"],
      },
    ],
    close_bracket: [
      {
        conditions: [
          { type: "frontmost_application_if", bundle_identifiers: VLC_APPS },
        ],
        key_code: "equal_sign",
      },
    ],
    open_bracket: [
      {
        conditions: [
          { type: "frontmost_application_if", bundle_identifiers: VLC_APPS },
        ],
        key_code: "hyphen",
      },
    ],
    // Space again inside APP sublayer opens Vorssaint Cockpit (F16)
    spacebar: { key_code: "f16", modifiers: HYPER_BACKEND_MODS },
  },
  false,
);

// 9. Direct Hyper Navigation, Editing & Backend Triggers (when hyper_mode == 1)
const directHyperNav = {
  description: "Hyper Direct Navigation, Editing & Backend Triggers",
  manipulators: [
    // Quick Arrows (keeps hyper_mode latched)
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "h", modifiers: { optional: ["any"] } },
      to: [{ key_code: "left_arrow" }],
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "j", modifiers: { optional: ["any"] } },
      to: [{ key_code: "down_arrow" }],
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "k", modifiers: { optional: ["any"] } },
      to: [{ key_code: "up_arrow" }],
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "l", modifiers: { optional: ["any"] } },
      to: [{ key_code: "right_arrow" }],
    },
    // Word navigation & Line start/end
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "y", modifiers: { optional: ["any"] } },
      to: [{ key_code: "left_arrow", modifiers: ["left_option"] }],
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "p", modifiers: { optional: ["any"] } },
      to: [{ key_code: "right_arrow", modifiers: ["left_option"] }],
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "0", modifiers: { optional: ["any"] } },
      to: [{ key_code: "left_arrow", modifiers: ["left_command"] }],
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: {
        key_code: "4",
        modifiers: { mandatory: ["shift"], optional: ["any"] },
      },
      to: [{ key_code: "right_arrow", modifiers: ["left_command"] }],
    },
    // Editing
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "i", modifiers: { optional: ["any"] } },
      to: [{ key_code: "delete_or_backspace", modifiers: ["left_option"] }],
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "period", modifiers: { optional: ["any"] } },
      to: [{ key_code: "delete_forward", modifiers: ["left_option"] }],
    },
    // AeroSpace Prev/Next & Close
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "left_arrow", modifiers: { optional: ["any"] } },
      to: [{ shell_command: `${AEROSPACE_BIN} workspace prev` }],
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "right_arrow", modifiers: { optional: ["any"] } },
      to: [{ shell_command: `${AEROSPACE_BIN} workspace next` }],
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "q", modifiers: { optional: ["any"] } },
      to: [{ shell_command: `${AEROSPACE_BIN} close` }],
    },
    // Vorssaint Screenshots & Radial Wheels via F13-F17 Backend Wires
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "3", modifiers: { optional: ["any"] } },
      to: [
        { key_code: "f13", modifiers: HYPER_BACKEND_MODS },
        ...resetAllVariables(),
      ],
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "4", modifiers: { optional: ["any"] } },
      to: [
        { key_code: "f14", modifiers: HYPER_BACKEND_MODS },
        ...resetAllVariables(),
      ],
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "r", modifiers: { optional: ["any"] } },
      to: [
        { key_code: "f17", modifiers: HYPER_BACKEND_MODS },
        ...resetAllVariables(),
      ],
    },
    // Shortcut Hub (Hyper + ? / Hyper + / / Hyper + Insert)
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "slash", modifiers: { optional: ["any"] } },
      to: [{ shell_command: CHEATSHEET_SCRIPT }, ...resetAllVariables()],
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "insert", modifiers: { optional: ["any"] } },
      to: [{ shell_command: CHEATSHEET_SCRIPT }, ...resetAllVariables()],
    },
    // Keybee Cockpit
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "keypad_num_lock", modifiers: { optional: ["any"] } },
      to: [
        { shell_command: "~/.local/bin/keybee-status" },
        ...resetAllVariables(),
      ],
    },
  ],
};

// 10. Mouse Rules (5-button mouse + Hyper + App-specific overrides)
const mouseRules = {
  description:
    "Mouse: Vorssaint Cockpit, AeroSpace, Hyper Window Move & App Overrides",
  manipulators: [
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { pointing_button: "button3", modifiers: { optional: ["any"] } },
      to: [{ shell_command: `${AEROSPACE_BIN} fullscreen` }],
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { pointing_button: "button4", modifiers: { optional: ["any"] } },
      to: [{ shell_command: `${AEROSPACE_BIN} move-node-to-workspace prev` }],
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { pointing_button: "button5", modifiers: { optional: ["any"] } },
      to: [{ shell_command: `${AEROSPACE_BIN} move-node-to-workspace next` }],
    },
    {
      type: "basic",
      from: {
        simultaneous: [
          { pointing_button: "button4" },
          { pointing_button: "button5" },
        ],
      },
      to: [{ shell_command: `${MEDIA_SCRIPT} toggle` }],
    },
    {
      type: "basic",
      conditions: [
        { type: "frontmost_application_if", bundle_identifiers: BROWSER_APPS },
      ],
      from: { pointing_button: "button3" },
      to_if_alone: [{ pointing_button: "button3" }],
      to_if_held_down: [{ key_code: "f16", modifiers: HYPER_BACKEND_MODS }],
    },
    {
      type: "basic",
      from: { pointing_button: "button3" },
      to_if_alone: [{ key_code: "escape" }],
      to_if_held_down: [{ key_code: "f16", modifiers: HYPER_BACKEND_MODS }],
    },
    {
      type: "basic",
      conditions: [
        { type: "frontmost_application_if", bundle_identifiers: CODE_APPS },
      ],
      from: { pointing_button: "button4" },
      to_if_alone: [{ key_code: "hyphen", modifiers: ["left_control"] }],
      to_if_held_down: [{ shell_command: `${AEROSPACE_BIN} workspace prev` }],
    },
    {
      type: "basic",
      conditions: [
        { type: "frontmost_application_if", bundle_identifiers: CODE_APPS },
      ],
      from: { pointing_button: "button5" },
      to_if_alone: [
        { key_code: "hyphen", modifiers: ["left_control", "left_shift"] },
      ],
      to_if_held_down: [{ shell_command: `${AEROSPACE_BIN} workspace next` }],
    },
    {
      type: "basic",
      from: { pointing_button: "button4" },
      to_if_alone: [{ key_code: "open_bracket", modifiers: ["command"] }],
      to_if_held_down: [{ shell_command: `${AEROSPACE_BIN} workspace prev` }],
    },
    {
      type: "basic",
      from: { pointing_button: "button5" },
      to_if_alone: [{ key_code: "close_bracket", modifiers: ["command"] }],
      to_if_held_down: [{ shell_command: `${AEROSPACE_BIN} workspace next` }],
    },
  ],
};

const volumeFixRule = {
  description: "Volume Up/Down via osascript + SketchyBar sync",
  manipulators: [
    {
      type: "basic",
      from: {
        consumer_key_code: "volume_increment",
        modifiers: { optional: ["any"] },
      },
      to: [
        {
          shell_command: `osascript -e 'set volume output volume ((output volume of (get volume settings)) + 6)' && ${SKETCHYBAR_BIN} --trigger volume_change`,
        },
      ],
    },
    {
      type: "basic",
      from: {
        consumer_key_code: "volume_decrement",
        modifiers: { optional: ["any"] },
      },
      to: [
        {
          shell_command: `osascript -e 'set volume output volume ((output volume of (get volume settings)) - 6)' && ${SKETCHYBAR_BIN} --trigger volume_change`,
        },
      ],
    },
  ],
};

const newRules = [
  ...preservedRules,
  exitHyperOrSublayers,
  ...hyperSources,
  sublayerV,
  sublayerT,
  sublayerW,
  sublayerM,
  sublayerC,
  sublayerApp,
  directHyperNav,
  mouseRules,
  volumeFixRule,
];

orig.profiles[0].complex_modifications.rules = newRules;

if (Array.isArray(orig.profiles[0].devices)) {
  for (const dev of orig.profiles[0].devices) {
    if (
      dev.identifiers?.vendor_id === 9354 &&
      dev.identifiers?.product_id === 33382
    ) {
      dev.ignore_vendor_events = false;
    }
  }
}

fs.writeFileSync(KARABINER_PATH, JSON.stringify(orig, null, 4));
console.log(
  "Successfully generated karabiner.json with " + newRules.length + " rules.",
);
