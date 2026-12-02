const fs = require('fs');

const orig = JSON.parse(fs.readFileSync('/Users/aaravshah2975/.config/karabiner/karabiner.json', 'utf8'));

// Identify rules to preserve (mouse & extra keys are now managed explicitly below)
const preservedRuleDescs = [
  "Toggle AeroSpace (Option + ')",
  "Keybee device-specific mappings",
  "Application key shortcuts for toggle apps"
];

const seenDescs = new Set();
const preservedRules = orig.profiles[0].complex_modifications.rules.filter(r => {
  if (preservedRuleDescs.includes(r.description) && !seenDescs.has(r.description)) {
    seenDescs.add(r.description);
    return true;
  }
  return false;
});

const ALL_SUBLAYERS = ["t"];

// Helper for sublayer actions
function createSublayer(leaderKey, sublayerName, description, mappings, persistent = false) {
  const manipulators = [];

  // Target key actions (active whenever this sublayer variable == 1, whether Hyper is still held or released)
  for (const [key, action] of Object.entries(mappings)) {
    const manip = {
      type: "basic",
      conditions: [
        {
          type: "variable_if",
          name: "hyper_sublayer_" + sublayerName,
          value: 1
        }
      ],
      from: {
        key_code: key,
        modifiers: { optional: ["any"] }
      }
    };

    const toList = [];
    if (action.shell_command) {
      let cmd = action.shell_command;
      if (!persistent) {
        cmd += " ; /opt/homebrew/bin/sketchybar --trigger hyper_sublayer_change SUBLAYER=OFF";
      }
      toList.push({ shell_command: cmd });
    } else if (action.key_code) {
      const toObj = { key_code: action.key_code };
      if (action.modifiers) toObj.modifiers = action.modifiers;
      toList.push(toObj);
      if (!persistent) {
        toList.push({
          shell_command: "/opt/homebrew/bin/sketchybar --trigger hyper_sublayer_change SUBLAYER=OFF"
        });
      }
    }

    // For one-shot sublayers (apps, browse, system, tools), reset sublayer variable on execution
    if (!persistent) {
      toList.push({
        set_variable: {
          name: "hyper_sublayer_" + sublayerName,
          value: 0
        }
      });
    }

    manip.to = toList;
    manipulators.push(manip);
  }

  // Leader key manipulator (arms sublayer variable when Hyper is held; modal, does not reset on leader key release)
  const leaderTo = [
    {
      set_variable: {
        name: "hyper_sublayer_" + sublayerName,
        value: 1
      }
    }
  ];
  // Reset other sublayers when switching
  for (const other of ALL_SUBLAYERS) {
    if (other !== sublayerName) {
      leaderTo.push({
        set_variable: {
          name: "hyper_sublayer_" + other,
          value: 0
        }
      });
    }
  }
  leaderTo.push({
    shell_command: "/opt/homebrew/bin/sketchybar --trigger hyper_sublayer_change SUBLAYER=" + leaderKey.toUpperCase()
  });

  manipulators.push({
    type: "basic",
    conditions: [
      {
        type: "variable_if",
        name: "hyper_mode",
        value: 1
      }
    ],
    from: {
      key_code: leaderKey,
      modifiers: { optional: ["any"] }
    },
    to: leaderTo
  });

  return {
    description: description,
    manipulators: manipulators
  };
}

// Actions to execute when Hyper key is released (only resets hyper_mode, leaves armed modal sublayers active)
const hyperReleaseActions = [
  { set_variable: { name: "hyper_mode", value: 0 } },
  { set_variable: { name: "hyper_sublayer_t", value: 0 } }
];

// 1. Dual-Role Hyper Source (Right Opt on Built-in, Right Alt on Pebble)
const hyperSources = [
  {
    description: "Hyper Key: Right Option / Right Alt (Built-in & Pebble)",
    manipulators: [
      {
        type: "basic",
        conditions: [
          {
            type: "device_if",
            identifiers: [
              { is_built_in_keyboard: true },
              { vendor_id: 9354, product_id: 33382 }
            ]
          }
        ],
        from: {
          key_code: "right_option",
          modifiers: { optional: ["any"] }
        },
        to: [
          { set_variable: { name: "hyper_mode", value: 1 } }
        ],
        to_after_key_up: hyperReleaseActions,
        to_if_alone: [
          { key_code: "right_option" }
        ]
      }
    ]
  }
];

// Cancel sublayers via Escape
const cancelSublayers = {
  description: "Cancel Sublayer Mode via Escape",
  manipulators: [
    ...ALL_SUBLAYERS.map(s => ({
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_sublayer_" + s, value: 1 }],
      from: { key_code: "escape", modifiers: { optional: ["any"] } },
      to: [
        ...ALL_SUBLAYERS.map(sub => ({ set_variable: { name: "hyper_sublayer_" + sub, value: 0 } })),
        { shell_command: "/opt/homebrew/bin/sketchybar --trigger hyper_sublayer_change SUBLAYER=OFF" }
      ]
    }))
  ]
};

// 2. Persistent Sublayers (moved one-shot sublayers O/B/S/C to Kando)
const sublayerT = createSublayer("t", "t", "Hyper Sublayer T (Tabs Navigation)", {
  h: { key_code: "left_arrow", modifiers: ["left_command", "left_option"] },
  l: { key_code: "right_arrow", modifiers: ["left_command", "left_option"] },
  w: { key_code: "w", modifiers: ["left_command"] },
  t: { key_code: "t", modifiers: ["left_command"] },
  r: { key_code: "r", modifiers: ["left_command", "left_shift"] },
  u: { key_code: "t", modifiers: ["left_command", "left_shift"] },
  d: { key_code: "i", modifiers: ["left_command", "left_option"] }
}, true);

// 3. Direct Hyper Navigation & Editing (when hyper_mode == 1)
const directHyperNav = {
  description: "Hyper Direct Navigation, Editing & Window Management",
  manipulators: [
    // Vim Navigation
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "h", modifiers: { optional: ["any"] } },
      to: [{ key_code: "left_arrow" }]
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "j", modifiers: { optional: ["any"] } },
      to: [{ key_code: "down_arrow" }]
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "k", modifiers: { optional: ["any"] } },
      to: [{ key_code: "up_arrow" }]
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "l", modifiers: { optional: ["any"] } },
      to: [{ key_code: "right_arrow" }]
    },
    // Word navigation
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "y", modifiers: { optional: ["any"] } },
      to: [{ key_code: "left_arrow", modifiers: ["left_option"] }]
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "p", modifiers: { optional: ["any"] } },
      to: [{ key_code: "right_arrow", modifiers: ["left_option"] }]
    },
    // Line start / end
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "0", modifiers: { optional: ["any"] } },
      to: [{ key_code: "left_arrow", modifiers: ["left_command"] }]
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "4", modifiers: { mandatory: ["shift"], optional: ["any"] } },
      to: [{ key_code: "right_arrow", modifiers: ["left_command"] }]
    },
    // Editing
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "i", modifiers: { optional: ["any"] } },
      to: [{ key_code: "delete_or_backspace", modifiers: ["left_option"] }]
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "period", modifiers: { optional: ["any"] } },
      to: [{ key_code: "delete_forward", modifiers: ["left_option"] }]
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "m", modifiers: { mandatory: ["shift"], optional: ["caps_lock"] } },
      to: [{ key_code: "delete_or_backspace", modifiers: ["left_command"] }]
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "m", modifiers: { optional: ["any"] } },
      to: [{ key_code: "k", modifiers: ["left_control"] }]
    },
    // AeroSpace Window Navigation
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "left_arrow", modifiers: { optional: ["any"] } },
      to: [{ shell_command: "/opt/homebrew/bin/aerospace workspace prev" }]
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "right_arrow", modifiers: { optional: ["any"] } },
      to: [{ shell_command: "/opt/homebrew/bin/aerospace workspace next" }]
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "q", modifiers: { optional: ["any"] } },
      to: [{ shell_command: "/opt/homebrew/bin/aerospace close" }]
    },
    // Shortcut Hub (Hyper + ? / Hyper + /)
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "slash", modifiers: { optional: ["any"] } },
      to: [{ shell_command: "/Users/aaravshah2975/.config/cheatsheet/show-cheatsheet.sh" }]
    },
    // Extra keys gated behind Hyper so normal NumLock / Insert work on Pebble
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "keypad_num_lock", modifiers: { optional: ["any"] } },
      to: [{ shell_command: "~/.local/bin/keybee-status" }]
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "insert", modifiers: { optional: ["any"] } },
      to: [{ shell_command: "/Users/aaravshah2975/.config/cheatsheet/show-cheatsheet.sh" }]
    },
    // Open Kando Pie Menu (Hyper + Space)
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "spacebar", modifiers: { optional: ["any"] } },
      to: [{ key_code: "spacebar", modifiers: ["left_control"] }]
    },
    // Open Vorssaint System & Media Wheel (Hyper + R -> Ctrl+Opt+Shift+R)
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { key_code: "r", modifiers: { optional: ["any"] } },
      to: [{ key_code: "r", modifiers: ["left_control", "left_option", "left_shift"] }]
    }
  ]
};

// 4. Mouse Rules (5-button mouse + Hyper + App-specific overrides)
const mouseRules = {
  description: "Mouse: Kando, AeroSpace, Hyper Window Move & App Overrides",
  manipulators: [
    // Hyper + Mouse Buttons
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { pointing_button: "button3", modifiers: { optional: ["any"] } },
      to: [{ shell_command: "/opt/homebrew/bin/aerospace fullscreen" }]
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { pointing_button: "button4", modifiers: { optional: ["any"] } },
      to: [{ shell_command: "/opt/homebrew/bin/aerospace move-node-to-workspace prev" }]
    },
    {
      type: "basic",
      conditions: [{ type: "variable_if", name: "hyper_mode", value: 1 }],
      from: { pointing_button: "button5", modifiers: { optional: ["any"] } },
      to: [{ shell_command: "/opt/homebrew/bin/aerospace move-node-to-workspace next" }]
    },
    // Button4 + Button5 chord -> Spotify Play/Pause
    {
      type: "basic",
      from: {
        simultaneous: [
          { pointing_button: "button4" },
          { pointing_button: "button5" }
        ]
      },
      to: [{ shell_command: "osascript -e 'tell application \"Spotify\" to playpause'" }]
    },
    // Middle button in Helium/Phi: Tap = native middle-click (new tab), Hold = Main Kando (Ctrl+Shift+Space)
    {
      type: "basic",
      conditions: [
        {
          type: "frontmost_application_if",
          bundle_identifiers: ["^com\\.helium\\.browser$", "^app\\.zen-browser\\.", "^com\\.phi\\."]
        }
      ],
      from: { pointing_button: "button3" },
      to_if_alone: [{ pointing_button: "button3" }],
      to_if_held_down: [{ key_code: "spacebar", modifiers: ["left_control", "left_shift"] }]
    },
    // Middle button everywhere else: Tap = Escape, Hold = Main Kando (Ctrl+Shift+Space)
    {
      type: "basic",
      from: { pointing_button: "button3" },
      to_if_alone: [{ key_code: "escape" }],
      to_if_held_down: [{ key_code: "spacebar", modifiers: ["left_control", "left_shift"] }]
    },
    // Button4/5 in VS Code & Cursor: Tap = Navigate Back/Forward, Hold = AeroSpace Prev/Next
    {
      type: "basic",
      conditions: [
        {
          type: "frontmost_application_if",
          bundle_identifiers: ["^com\\.microsoft\\.VSCode$", "^com\\.todesktop\\.230313mzl4w4u92$"]
        }
      ],
      from: { pointing_button: "button4" },
      to_if_alone: [{ key_code: "hyphen", modifiers: ["left_control"] }],
      to_if_held_down: [{ shell_command: "/opt/homebrew/bin/aerospace workspace prev" }]
    },
    {
      type: "basic",
      conditions: [
        {
          type: "frontmost_application_if",
          bundle_identifiers: ["^com\\.microsoft\\.VSCode$", "^com\\.todesktop\\.230313mzl4w4u92$"]
        }
      ],
      from: { pointing_button: "button5" },
      to_if_alone: [{ key_code: "hyphen", modifiers: ["left_control", "left_shift"] }],
      to_if_held_down: [{ shell_command: "/opt/homebrew/bin/aerospace workspace next" }]
    },
    // Button4/5 everywhere else: Tap = Cmd+[/], Hold = AeroSpace Prev/Next
    {
      type: "basic",
      from: { pointing_button: "button4" },
      to_if_alone: [{ key_code: "open_bracket", modifiers: ["command"] }],
      to_if_held_down: [{ shell_command: "/opt/homebrew/bin/aerospace workspace prev" }]
    },
    {
      type: "basic",
      from: { pointing_button: "button5" },
      to_if_alone: [{ key_code: "close_bracket", modifiers: ["command"] }],
      to_if_held_down: [{ shell_command: "/opt/homebrew/bin/aerospace workspace next" }]
    }
  ]
};

// Volume Up/Down via osascript + SketchyBar sync (VirtualHIDDevice consumer volume events are ignored by macOS)
const volumeFixRule = {
  description: "Volume Up/Down via osascript + SketchyBar sync",
  manipulators: [
    {
      type: "basic",
      from: { consumer_key_code: "volume_increment", modifiers: { optional: ["any"] } },
      to: [{ shell_command: "osascript -e 'set volume output volume ((output volume of (get volume settings)) + 6)' && /opt/homebrew/bin/sketchybar --trigger volume_change" }]
    },
    {
      type: "basic",
      from: { consumer_key_code: "volume_decrement", modifiers: { optional: ["any"] } },
      to: [{ shell_command: "osascript -e 'set volume output volume ((output volume of (get volume settings)) - 6)' && /opt/homebrew/bin/sketchybar --trigger volume_change" }]
    }
  ]
};

// Combine all rules
const newRules = [
  ...preservedRules,
  ...hyperSources,
  cancelSublayers,
  sublayerT,
  directHyperNav,
  mouseRules,
  volumeFixRule
];

orig.profiles[0].complex_modifications.rules = newRules;

// Allow Pebble vendor/media events (e.g. volume keys) and ensure profile fn_function_keys has standard media/volume defaults
if (Array.isArray(orig.profiles[0].devices)) {
  for (const dev of orig.profiles[0].devices) {
    if (dev.identifiers?.vendor_id === 9354 && dev.identifiers?.product_id === 33382) {
      dev.ignore_vendor_events = false;
    }
  }
}
if (!orig.profiles[0].fn_function_keys) {
  orig.profiles[0].fn_function_keys = [
    { from: { key_code: "f1" }, to: [{ consumer_key_code: "display_brightness_decrement" }] },
    { from: { key_code: "f2" }, to: [{ consumer_key_code: "display_brightness_increment" }] },
    { from: { key_code: "f3" }, to: [{ apple_vendor_keyboard_key_code: "mission_control" }] },
    { from: { key_code: "f4" }, to: [{ apple_vendor_keyboard_key_code: "spotlight" }] },
    { from: { key_code: "f5" }, to: [{ consumer_key_code: "dictation" }] },
    { from: { key_code: "f6" }, to: [{ key_code: "f6" }] },
    { from: { key_code: "f7" }, to: [{ consumer_key_code: "rewind" }] },
    { from: { key_code: "f8" }, to: [{ consumer_key_code: "play_or_pause" }] },
    { from: { key_code: "f9" }, to: [{ consumer_key_code: "fast_forward" }] },
    { from: { key_code: "f10" }, to: [{ consumer_key_code: "mute" }] },
    { from: { key_code: "f11" }, to: [{ consumer_key_code: "volume_decrement" }] },
    { from: { key_code: "f12" }, to: [{ consumer_key_code: "volume_increment" }] }
  ];
}

fs.writeFileSync('/Users/aaravshah2975/.config/karabiner/karabiner.json', JSON.stringify(orig, null, 4));
console.log('Successfully generated karabiner.json with ' + newRules.length + ' rules.');
