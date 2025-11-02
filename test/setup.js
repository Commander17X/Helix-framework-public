/**
 * Test Setup
 * Global test configuration and mocks
 */

// Mock FiveM environment
global.GetConvar = (key, defaultValue) => {
  const mockConfig = {
    'sv_maxclients': '64',
    'gametype': 'gta5',
    'mapname': 'gta5',
    'sv_hostname': 'Test Server'
  };
  return mockConfig[key] || defaultValue || '';
};

global.GetConvarInt = (key, defaultValue) => {
  return parseInt(global.GetConvar(key, defaultValue.toString()));
};

global.GetNumResources = () => 5;
global.GetResourceByFindIndex = (index) => {
  const resources = ['helix-core', 'oxmysql', 'pma-voice', 'mapmanager', 'chat'];
  return resources[index] || null;
};

global.GetResourceState = (resource) => {
  return resource === 'helix-core' ? 'started' : 'stopped';
};

global.GetNumPlayerIndices = () => 0;
global.GetPlayers = () => [];

// Mock MySQL
global.MySQL = {
  Async: {
    execute: async (query, params, callback) => {
      if (callback) callback(true);
      return true;
    },
    fetchAll: async (query, params, callback) => {
      const mockData = [];
      if (callback) callback(mockData);
      return mockData;
    },
    fetchScalar: async (query, params, callback) => {
      const mockData = null;
      if (callback) callback(mockData);
      return mockData;
    }
  },
  Sync: {
    fetchAll: (query, params) => [],
    fetchScalar: (query, params) => null
  },
  ready: (callback) => setTimeout(callback, 100)
};

// Mock Helix Framework
global.Helix = {
  Logger: {
    Info: (...args) => console.log('[INFO]', ...args),
    Warn: (...args) => console.warn('[WARN]', ...args),
    Error: (...args) => console.error('[ERROR]', ...args),
    Fatal: (...args) => console.error('[FATAL]', ...args),
    TryCatch: (fn, errHandler) => {
      try {
        return fn();
      } catch (error) {
        if (errHandler) errHandler(error);
      }
    }
  },
  Utils: {
    GenerateUUID: () => 'test-uuid-' + Date.now(),
    GetUptime: () => '0s',
    GetCPUUsage: () => '0%',
    GetMemoryUsage: () => '0MB',
    GetDiskUsage: () => '0GB'
  }
};

// Mock Config
global.Config = {
  Version: '1.0.0',
  UseMySQL: false,
  Logging: {
    Enabled: true,
    Level: 'INFO'
  },
  Economy: {
    StartingMoney: 500,
    StartingBank: 1000
  }
};

// Mock React for testing
global.React = {
  createElement: (type, props, ...children) => ({
    type,
    props: { ...props, children }
  }),
  useState: (initial) => [initial, (setter) => setter],
  useEffect: (callback) => callback(),
  useCallback: (fn) => fn,
  useMemo: (fn) => fn(),
  createContext: () => ({
    Provider: ({ children }) => children,
    Consumer: ({ children }) => children(null)
  }),
  useContext: () => ({
    state: { player: { money: 1000 } },
    actions: {
      updatePlayerMoney: (amount) => console.log('Update money:', amount)
    }
  })
};

// Mock styled-components
global.styled = (tag) => (styles) => ({
  type: `styled.${tag}`,
  styles,
  createElement: (props) => ({
    type: tag,
    props: {
      ...props,
      className: `styled-${tag}`
    }
  })
});

// Mock Framer Motion
global.framerMotion = {
  motion: {
    div: (props) => ({ type: 'motion.div', props })
  },
  AnimatePresence: ({ children }) => children,
  useAnimation: () => ({
    start: async () => {},
    stop: () => {}
  })
};

// Console override for cleaner test output
const originalConsole = { ...console };

global.beforeEach(() => {
  console.log = jest.fn();
  console.warn = jest.fn();
  console.error = jest.fn();
});

global.afterEach(() => {
  console.log = originalConsole.log;
  console.warn = originalConsole.warn;
  console.error = originalConsole.error;
});

// Global test utilities
global.testUtils = {
  wait: (ms) => new Promise(resolve => setTimeout(resolve, ms)),

  mockFiveMBridge: () => ({
    sendData: jest.fn(),
    getInventory: jest.fn().mockResolvedValue([]),
    useItem: jest.fn().mockResolvedValue(true),
    getPlayerData: jest.fn().mockResolvedValue({ id: 1, name: 'Test Player' })
  }),

  mockDatabase: () => ({
    execute: jest.fn().mockResolvedValue(true),
    fetchAll: jest.fn().mockResolvedValue([]),
    fetchScalar: jest.fn().mockResolvedValue(null)
  }),

  createMockComponent: (props = {}) => ({
    type: 'div',
    props: {
      children: 'Mock Component',
      ...props
    }
  })
};
