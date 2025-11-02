-- Helix-Core Global Table Initialization
-- This must be loaded BEFORE any other modules that access Helix.*

Helix = {}

-- Initialize main framework tables
Helix.Logger = {}
Helix.CoreManager = {}
Helix.Items = {}
Helix.PlayerManager = {}
Helix.Database = {}
Helix.AntiCheat = {}
Helix.Inventory = {}
Helix.Jobs = {}
Helix.Banking = {}
Helix.Shops = {}
Helix.Vehicles = {}
Helix.Housing = {}
Helix.Staff = {}
Helix.WebStore = {}
Helix.WebPanel = {}
Helix.CLITools = {}
Helix.SetupWizard = {}
Helix.Security = {}

-- Framework version
Helix.Version = "1.0.0"
Helix.FrameworkName = "Helix-Core"

print("^2[Helix-Core]^7 Global table initialized successfully")
