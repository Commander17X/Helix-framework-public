import React, { createContext, useContext, useReducer, useEffect } from 'react';

// Helix Context
const HelixContext = createContext();

// Initial state
const initialState = {
  // Player data
  player: {
    id: null,
    name: '',
    money: 0,
    bank: 0,
    job: 'unemployed',
    grade: 0,
    inventory: [],
    position: { x: 0, y: 0, z: 0 }
  },

  // UI States
  ui: {
    showInventory: false,
    showShops: false,
    showVehicles: false,
    showHousing: false,
    showStaff: false,
    showRadialMenu: false,
    showContextMenu: false,
    showSkillCheck: false,
    showActionPanel: false,
    showNPCDialog: false
  },

  // Game data
  game: {
    shops: [],
    vehicles: [],
    properties: [],
    staff: [],
    notifications: []
  },

  // Settings
  settings: {
    theme: 'dark',
    language: 'en',
    soundEnabled: true,
    notificationsEnabled: true
  }
};

// Actions
const ACTIONS = {
  // Player actions
  SET_PLAYER_DATA: 'SET_PLAYER_DATA',
  UPDATE_PLAYER_MONEY: 'UPDATE_PLAYER_MONEY',
  UPDATE_PLAYER_BANK: 'UPDATE_PLAYER_BANK',
  UPDATE_PLAYER_JOB: 'UPDATE_PLAYER_JOB',
  UPDATE_PLAYER_INVENTORY: 'UPDATE_PLAYER_INVENTORY',
  UPDATE_PLAYER_POSITION: 'UPDATE_PLAYER_POSITION',

  // UI actions
  TOGGLE_INVENTORY: 'TOGGLE_INVENTORY',
  TOGGLE_SHOPS: 'TOGGLE_SHOPS',
  TOGGLE_VEHICLES: 'TOGGLE_VEHICLES',
  TOGGLE_HOUSING: 'TOGGLE_HOUSING',
  TOGGLE_STAFF: 'TOGGLE_STAFF',
  TOGGLE_RADIAL_MENU: 'TOGGLE_RADIAL_MENU',
  TOGGLE_CONTEXT_MENU: 'TOGGLE_CONTEXT_MENU',
  TOGGLE_SKILL_CHECK: 'TOGGLE_SKILL_CHECK',
  TOGGLE_ACTION_PANEL: 'TOGGLE_ACTION_PANEL',
  TOGGLE_NPC_DIALOG: 'TOGGLE_NPC_DIALOG',

  // Game data actions
  SET_SHOPS: 'SET_SHOPS',
  SET_VEHICLES: 'SET_VEHICLES',
  SET_PROPERTIES: 'SET_PROPERTIES',
  SET_STAFF: 'SET_STAFF',

  // Settings actions
  UPDATE_SETTINGS: 'UPDATE_SETTINGS'
};

// Reducer
function helixReducer(state, action) {
  switch (action.type) {
    case ACTIONS.SET_PLAYER_DATA:
      return {
        ...state,
        player: { ...state.player, ...action.payload }
      };

    case ACTIONS.UPDATE_PLAYER_MONEY:
      return {
        ...state,
        player: { ...state.player, money: action.payload }
      };

    case ACTIONS.UPDATE_PLAYER_BANK:
      return {
        ...state,
        player: { ...state.player, bank: action.payload }
      };

    case ACTIONS.UPDATE_PLAYER_JOB:
      return {
        ...state,
        player: { ...state.player, job: action.payload.job, grade: action.payload.grade }
      };

    case ACTIONS.UPDATE_PLAYER_INVENTORY:
      return {
        ...state,
        player: { ...state.player, inventory: action.payload }
      };

    case ACTIONS.UPDATE_PLAYER_POSITION:
      return {
        ...state,
        player: { ...state.player, position: action.payload }
      };

    case ACTIONS.TOGGLE_INVENTORY:
      return {
        ...state,
        ui: { ...state.ui, showInventory: action.payload ?? !state.ui.showInventory }
      };

    case ACTIONS.TOGGLE_SHOPS:
      return {
        ...state,
        ui: { ...state.ui, showShops: action.payload ?? !state.ui.showShops }
      };

    case ACTIONS.TOGGLE_VEHICLES:
      return {
        ...state,
        ui: { ...state.ui, showVehicles: action.payload ?? !state.ui.showVehicles }
      };

    case ACTIONS.TOGGLE_HOUSING:
      return {
        ...state,
        ui: { ...state.ui, showHousing: action.payload ?? !state.ui.showHousing }
      };

    case ACTIONS.TOGGLE_STAFF:
      return {
        ...state,
        ui: { ...state.ui, showStaff: action.payload ?? !state.ui.showStaff }
      };

    case ACTIONS.TOGGLE_RADIAL_MENU:
      return {
        ...state,
        ui: { ...state.ui, showRadialMenu: action.payload ?? !state.ui.showRadialMenu }
      };

    case ACTIONS.TOGGLE_CONTEXT_MENU:
      return {
        ...state,
        ui: { ...state.ui, showContextMenu: action.payload ?? !state.ui.showContextMenu }
      };

    case ACTIONS.TOGGLE_SKILL_CHECK:
      return {
        ...state,
        ui: { ...state.ui, showSkillCheck: action.payload ?? !state.ui.showSkillCheck }
      };

    case ACTIONS.TOGGLE_ACTION_PANEL:
      return {
        ...state,
        ui: { ...state.ui, showActionPanel: action.payload ?? !state.ui.showActionPanel }
      };

    case ACTIONS.TOGGLE_NPC_DIALOG:
      return {
        ...state,
        ui: { ...state.ui, showNPCDialog: action.payload ?? !state.ui.showNPCDialog }
      };

    case ACTIONS.SET_SHOPS:
      return {
        ...state,
        game: { ...state.game, shops: action.payload }
      };

    case ACTIONS.SET_VEHICLES:
      return {
        ...state,
        game: { ...state.game, vehicles: action.payload }
      };

    case ACTIONS.SET_PROPERTIES:
      return {
        ...state,
        game: { ...state.game, properties: action.payload }
      };

    case ACTIONS.SET_STAFF:
      return {
        ...state,
        game: { ...state.game, staff: action.payload }
      };

    case ACTIONS.UPDATE_SETTINGS:
      return {
        ...state,
        settings: { ...state.settings, ...action.payload }
      };

    default:
      return state;
  }
}

// Provider Component
export function HelixProvider({ children }) {
  const [state, dispatch] = useReducer(helixReducer, initialState);

  // Actions
  const actions = {
    // Player actions
    setPlayerData: (data) => dispatch({ type: ACTIONS.SET_PLAYER_DATA, payload: data }),
    updatePlayerMoney: (money) => dispatch({ type: ACTIONS.UPDATE_PLAYER_MONEY, payload: money }),
    updatePlayerBank: (bank) => dispatch({ type: ACTIONS.UPDATE_PLAYER_BANK, payload: bank }),
    updatePlayerJob: (job, grade) => dispatch({ type: ACTIONS.UPDATE_PLAYER_JOB, payload: { job, grade } }),
    updatePlayerInventory: (inventory) => dispatch({ type: ACTIONS.UPDATE_PLAYER_INVENTORY, payload: inventory }),
    updatePlayerPosition: (position) => dispatch({ type: ACTIONS.UPDATE_PLAYER_POSITION, payload: position }),

    // UI actions
    toggleInventory: (show) => dispatch({ type: ACTIONS.TOGGLE_INVENTORY, payload: show }),
    toggleShops: (show) => dispatch({ type: ACTIONS.TOGGLE_SHOPS, payload: show }),
    toggleVehicles: (show) => dispatch({ type: ACTIONS.TOGGLE_VEHICLES, payload: show }),
    toggleHousing: (show) => dispatch({ type: ACTIONS.TOGGLE_HOUSING, payload: show }),
    toggleStaff: (show) => dispatch({ type: ACTIONS.TOGGLE_STAFF, payload: show }),
    toggleRadialMenu: (show) => dispatch({ type: ACTIONS.TOGGLE_RADIAL_MENU, payload: show }),
    toggleContextMenu: (show) => dispatch({ type: ACTIONS.TOGGLE_CONTEXT_MENU, payload: show }),
    toggleSkillCheck: (show) => dispatch({ type: ACTIONS.TOGGLE_SKILL_CHECK, payload: show }),
    toggleActionPanel: (show) => dispatch({ type: ACTIONS.TOGGLE_ACTION_PANEL, payload: show }),
    toggleNPCDialog: (show) => dispatch({ type: ACTIONS.TOGGLE_NPC_DIALOG, payload: show }),

    // Game data actions
    setShops: (shops) => dispatch({ type: ACTIONS.SET_SHOPS, payload: shops }),
    setVehicles: (vehicles) => dispatch({ type: ACTIONS.SET_VEHICLES, payload: vehicles }),
    setProperties: (properties) => dispatch({ type: ACTIONS.SET_PROPERTIES, payload: properties }),
    setStaff: (staff) => dispatch({ type: ACTIONS.SET_STAFF, payload: staff }),

    // Settings actions
    updateSettings: (settings) => dispatch({ type: ACTIONS.UPDATE_SETTINGS, payload: settings }),

    // Utility actions
    resetUI: () => {
      dispatch({ type: ACTIONS.TOGGLE_INVENTORY, payload: false });
      dispatch({ type: ACTIONS.TOGGLE_SHOPS, payload: false });
      dispatch({ type: ACTIONS.TOGGLE_VEHICLES, payload: false });
      dispatch({ type: ACTIONS.TOGGLE_HOUSING, payload: false });
      dispatch({ type: ACTIONS.TOGGLE_STAFF, payload: false });
      dispatch({ type: ACTIONS.TOGGLE_RADIAL_MENU, payload: false });
      dispatch({ type: ACTIONS.TOGGLE_CONTEXT_MENU, payload: false });
      dispatch({ type: ACTIONS.TOGGLE_SKILL_CHECK, payload: false });
      dispatch({ type: ACTIONS.TOGGLE_ACTION_PANEL, payload: false });
      dispatch({ type: ACTIONS.TOGGLE_NPC_DIALOG, payload: false });
    }
  };

  // Initialize data on mount
  useEffect(() => {
    // Listen for FiveM messages to update state
    const handleMessage = (event) => {
      const data = event.data;

      switch (data.type) {
        case 'updatePlayerData':
          actions.setPlayerData(data.player);
          break;
        case 'updateInventory':
          actions.updatePlayerInventory(data.inventory);
          break;
        case 'updateShops':
          actions.setShops(data.shops);
          break;
        case 'updateVehicles':
          actions.setVehicles(data.vehicles);
          break;
        case 'updateProperties':
          actions.setProperties(data.properties);
          break;
        case 'updateStaff':
          actions.setStaff(data.staff);
          break;
        case 'showInventory':
          actions.toggleInventory(true);
          break;
        case 'hideInventory':
          actions.toggleInventory(false);
          break;
        case 'showShops':
          actions.toggleShops(true);
          break;
        case 'hideShops':
          actions.toggleShops(false);
          break;
        // Add more message handlers as needed
      }
    };

    window.addEventListener('message', handleMessage);

    return () => {
      window.removeEventListener('message', handleMessage);
    };
  }, []);

  const value = {
    state,
    actions
  };

  return (
    <HelixContext.Provider value={value}>
      {children}
    </HelixContext.Provider>
  );
}

// Custom hook to use Helix context
export function useHelix() {
  const context = useContext(HelixContext);
  if (!context) {
    throw new Error('useHelix must be used within a HelixProvider');
  }
  return context;
}

// Export actions for external use
export { ACTIONS };
export default HelixContext;
