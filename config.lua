-- hMe by Hyveyyy
-- hMe by Hyveyyy
Config = {}
Config.Prefix = "La personne"
Config.Progressive = ""        

Config.IncludePlayerName = false

-- ===== Commands =====
Config.Commands = {
  me = "me"
}

Config.TextThemes = {
  default = {
    label = "Default",
    scale = {0.35, 0.35},
    font = 4,
    color = {255, 255, 255, 215},
    background = true,
    backgroundAlpha = 120,
    zOffset = 1.0,
  },

  neon = {
    label = "Neon (cyan, no box)",
    scale = {0.45, 0.45},
    font = 4,
    color = {0, 255, 255, 255}, 
    background = false,
    backgroundAlpha = 0,
    zOffset = 1.05,
  },

  simple = {
    label = "Simple (Simple white, no box)",
    scale = {0.40, 0.40},
    font = 0,
    color = {255, 255, 255, 255},
    backgroundAlpha = 180,
    zOffset = 1.10,
  },

  dark = {
    label = "Dark (muted gray)",
    scale = {0.35, 0.35},
    font = 4,
    color = {200, 200, 200, 255},
    background = true,
    backgroundAlpha = 200,
    zOffset = 1.0,
  },

  big = {
    label = "Big (large clean text)",
    scale = {0.55, 0.55},
    font = 4,
    color = {255, 255, 255, 255},
    background = false,
    backgroundAlpha = 0,
    zOffset = 1.15,
  },

  police = {
    label = "Police (blue box)",
    scale = {0.40, 0.40},
    font = 4,
    color = {173, 216, 230, 255}, 
    background = true,
    backgroundAlpha = 180,
    zOffset = 1.05,
  },
}

Config.TextTheme = "simple"


Config.EnableChatSuggestion = true

Config.DurationMs  = 5000   
Config.MaxDistance = 25.0
Config.ZOffset     = 1.0
Config.CooldownMs = 1500

Config.Presets = {
  fouille     = "est entrain de vous fouiller.",
  ouvrecoffre = "ouvre le coffre.",
  menotte     = "pose les menottes.",
  retiremen   = "retire les menottes.",
  soigne      = "est entrain de vous soigner.",
  facture     = "rédige une facture.",
  repare      = "répare le véhicule.",
  nettoie     = "nettoie la zone.",
}

Config.Emojis = {
    happy     = "😃",
    sad       = "😢",
    angry     = "😡",
    wtf       = "🤨",
    love      = "❤️",
    shocked   = "😱",
    bored     = "🥱",
    dead      = "💀",
    laugh     = "😂",
    blush     = "😊",
    cry       = "😭",
    sick      = "🤢",
    nerd      = "🤓",
    cool      = "😎",
    pray      = "🙏",
    sus       = "🧐",
    fire      = "🔥",
    mindblown = "🤯",
    dissapointed = "😞",
}


Config.Idle = {
  Enabled = true,
  StopKey = 73, -- INPUT_VEH_DUCK
  HintIntervalMs = 3000,
  StopMessageDuration = 3000,
  Actions = {
    pee = {
      command      = "pee",
      startMessage = "La personne est en train de faire pipi.",
      stopMessage  = "La personne a terminé de faire pipi.",
      description  = "Commencer à uriner (animation loop jusqu'à X)",
    },
    poop = {
      command      = "poop",
      startMessage = "La personne est en train de faire caca.",
      stopMessage  = "La personne a terminé de faire caca.",
      description  = "Commencer à aller aux toilettes (animation loop jusqu'à X)",
    },
    smoke = {
      command      = "smoke",
      startMessage = "La personne commence à fumer.",
      stopMessage  = "La personne a arrêté de fumer.",
      description  = "Commencer à fumer (animation loop jusqu'à X)",
    },
  }
}
