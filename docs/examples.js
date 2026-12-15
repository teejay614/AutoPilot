const EXAMPLES = {"WAR/SAM": {
  "abilities": [
    {
      "blocked_by": [354],
      "buff": 353,
      "name": "Hasso",
      "on": true
    },
    {"fuel": true, "max_tp": 2000, "name": "Meditate", "on": true, "when": "always"},
    {"buff": 56, "name": "Berserk", "on": true, "tp": 1000},
    {"buff": 58, "name": "Aggressor", "on": true, "tp": 1000},
    {
      "blocked_by": [460],
      "buff": 68,
      "name": "Warcry",
      "on": true,
      "tp": 1000
    },
    {
      "blocked_by": [68],
      "buff": 460,
      "name": "Blood Rage",
      "on": true,
      "tp": 1000
    },
    {"buff": 405, "name": "Retaliation", "on": true},
    {"buff": 435, "name": "Restraint", "on": true},
    {"enemy": true, "name": "Tomahawk", "on": false, "tp": 1000},
    {"buff": 340, "name": "Warrior's Charge", "on": true, "timing": "before_ws"},
    {"buff": 408, "chain_only": true, "name": "Sekkanoki", "on": true, "timing": "before_ws"},
    {"buff": 44, "name": "Mighty Strikes", "on": false, "tp": 1000},
    {"buff": 490, "name": "Brazen Rush", "on": false, "tp": 1000},
    {"enemy": true, "name": "Provoke", "on": false}
  ],
  "app": "AutoPilot",
  "chain": {
    "custom": {
      "Great Axe": ["Full Break", "Upheaval", "Ukko's Fury"]
    },
    "mode": "auto",
    "start_tp": 2000
  },
  "chase": false,
  "job": "WAR",
  "low_hp": {"hpp": 50, "mode": "DT", "on": false, "restore": 80},
  "sub": "SAM",
  "version": 1,
  "ws": {
    "avoid": ["Fell Cleave", "Circle Blade", "Cyclone", "Sonic Thrust"],
    "on": true,
    "prefer": {
      "Axe": ["Decimation", "Ruinator", "Cloudsplitter"],
      "Dagger": ["Aeolian Edge", "Evisceration"],
      "Great Axe": ["Upheaval", "Ukko's Fury", "King's Justice", "Full Break", "Steel Cyclone"],
      "Polearm": ["Impulse Drive", "Stardiver"],
      "Sword": ["Savage Blade"]
    },
    "prefer_by_mode": {
      "Ukonvasara": ["Ukko's Fury", "Upheaval", "King's Justice", "Full Break"]
    },
    "tp": 1000
  }
}
};
