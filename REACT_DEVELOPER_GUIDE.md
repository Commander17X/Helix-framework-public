# Helix-Core React Developer Guide 🎨

Welcome to the Helix-Core React Developer Guide! This guide will help you create beautiful, interactive React applications for FiveM using the Helix-Core framework.

## 📋 Table of Contents

- [Getting Started](#getting-started)
- [Project Structure](#project-structure)
- [Core Concepts](#core-concepts)
- [Creating Components](#creating-components)
- [State Management](#state-management)
- [Styling & Themes](#styling--themes)
- [FiveM Integration](#fivem-integration)
- [Hooks & Utilities](#hooks--utilities)
- [Publishing Addons](#publishing-addons)
- [Best Practices](#best-practices)
- [Examples](#examples)

## 🚀 Getting Started

### Prerequisites

- **Node.js** 16+ (Download from [nodejs.org](https://nodejs.org))
- **Yarn** or **npm** package manager
- **FiveM Server** with Helix-Core installed
- Basic knowledge of **React** and **JavaScript**

### Installation & Setup

1. **Install Dependencies**
   ```bash
   cd helix-core
   npm install
   # or
   yarn install
   ```

2. **Development Server**
   ```bash
   npm run start
   # Opens browser at http://localhost:3000
   ```

3. **Build for Production**
   ```bash
   npm run build
   # Outputs to nui/ directory
   ```

4. **Watch Mode (Auto-rebuild)**
   ```bash
   npm run watch
   ```

### Development Workflow

```
1. Edit React code in src/
2. Run npm run watch
3. Test in FiveM with /helix dev
4. Build with npm run build
5. Deploy to production
```

## 🏗️ Project Structure

```
helix-core/
├── src/                    # React source code
│   ├── index.js           # Entry point
│   ├── App.jsx            # Main app component
│   ├── context/           # React context providers
│   │   ├── HelixContext.jsx    # Main state management
│   │   └── NotificationContext.jsx
│   ├── components/        # Reusable UI components
│   │   ├── Inventory/     # Component folders
│   │   │   ├── index.jsx
│   │   │   └── styles.js
│   │   ├── common/        # Shared components
│   │   │   ├── Button.jsx
│   │   │   ├── Modal.jsx
│   │   │   └── Input.jsx
│   │   └── ui/            # Base UI components
│   ├── hooks/             # Custom React hooks
│   │   ├── useInventory.js
│   │   ├── usePlayer.js
│   │   └── useNotifications.js
│   ├── utils/             # Utility functions
│   │   ├── fiveMBridge.js # FiveM communication
│   │   ├── formatters.js
│   │   └── validators.js
│   └── styles/            # Global styles & themes
│       ├── theme.js
│       ├── globalStyles.js
│       └── animations.js
├── nui/                   # Built files (auto-generated)
└── webpack.config.js      # Build configuration
```

## 🧠 Core Concepts

### Helix Context System

Helix-Core uses React Context for state management:

```jsx
import { useHelix } from '../context/HelixContext';

function MyComponent() {
  const { state, actions } = useHelix();

  // Access player data
  const player = state.player;

  // Use actions
  const handleClick = () => {
    actions.showNotification({
      type: 'success',
      title: 'Hello!',
      text: 'This is a notification'
    });
  };

  return (
    <div>
      <h1>Welcome, {player.name}!</h1>
      <button onClick={handleClick}>Show Notification</button>
    </div>
  );
}
```

### Component Lifecycle

Components follow React patterns with FiveM integration:

```jsx
import React, { useEffect, useState } from 'react';
import { useHelix } from '../context/HelixContext';

function Inventory() {
  const { state, actions } = useHelix();
  const [items, setItems] = useState([]);

  useEffect(() => {
    // Component mounted - load data
    loadInventory();

    // Listen for updates
    const handleUpdate = (data) => {
      setItems(data.inventory);
    };

    // Subscribe to FiveM events
    window.addEventListener('inventoryUpdate', handleUpdate);

    // Cleanup on unmount
    return () => {
      window.removeEventListener('inventoryUpdate', handleUpdate);
    };
  }, []);

  const loadInventory = async () => {
    try {
      const inventory = await fiveMBridge.getInventory();
      setItems(inventory);
    } catch (error) {
      console.error('Failed to load inventory:', error);
    }
  };

  // Only render when visible
  if (!state.ui.showInventory) return null;

  return (
    <div className="inventory">
      {items.map(item => (
        <div key={item.name} className="item">
          {item.label} x{item.amount}
        </div>
      ))}
    </div>
  );
}
```

## 🧩 Creating Components

### Basic Component Structure

```jsx
// components/MyComponent/index.jsx
import React from 'react';
import styled from 'styled-components';
import { useHelix } from '../../context/HelixContext';

// Styled components
const Container = styled.div`
  background: ${({ theme }) => theme.colors.background.primary};
  border-radius: ${({ theme }) => theme.borderRadius.lg};
  padding: ${({ theme }) => theme.spacing[4]};
`;

const Title = styled.h2`
  color: ${({ theme }) => theme.colors.text.primary};
  margin-bottom: ${({ theme }) => theme.spacing[4]};
`;

// Main component
function MyComponent() {
  const { state, actions } = useHelix();

  const handleAction = () => {
    // Component logic
    actions.showNotification({
      type: 'info',
      title: 'Action Performed',
      text: 'Something happened!'
    });
  };

  return (
    <Container>
      <Title>My Custom Component</Title>
      <button onClick={handleAction}>
        Do Something
      </button>
    </Container>
  );
}

export default MyComponent;
```

### Advanced Component with Hooks

```jsx
// components/MyComponent/index.jsx
import React, { useState, useEffect } from 'react';
import styled from 'styled-components';
import { motion, AnimatePresence } from 'framer-motion';
import { useHelix } from '../../context/HelixContext';
import { useNotifications } from '../../hooks/useNotifications';
import { FaTimes } from 'react-icons/fa';

const Modal = styled(motion.div)`
  position: fixed;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -50%);
  background: ${({ theme }) => theme.colors.background.primary};
  border-radius: ${({ theme }) => theme.borderRadius.xl};
  padding: ${({ theme }) => theme.spacing[6]};
  box-shadow: ${({ theme }) => theme.shadows.xl};
  z-index: ${({ theme }) => theme.zIndex.modal};
  max-width: 500px;
  width: 90vw;
`;

const Header = styled.div`
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: ${({ theme }) => theme.spacing[4]};
`;

function MyComponent() {
  const { state, actions } = useHelix();
  const { showNotification } = useNotifications();
  const [isVisible, setIsVisible] = useState(false);
  const [data, setData] = useState(null);

  useEffect(() => {
    // Load component data when it becomes visible
    if (state.ui.showMyComponent && !data) {
      loadData();
    }
  }, [state.ui.showMyComponent, data]);

  const loadData = async () => {
    try {
      // Load data from FiveM
      const result = await fiveMBridge.fetchServer('getMyData');
      setData(result.data);
    } catch (error) {
      showNotification({
        type: 'error',
        title: 'Error',
        text: 'Failed to load data'
      });
    }
  };

  const handleClose = () => {
    actions.toggleMyComponent(false);
  };

  const handleSubmit = async (formData) => {
    try {
      await fiveMBridge.sendData('myComponentAction', formData);
      showNotification({
        type: 'success',
        title: 'Success',
        text: 'Action completed!'
      });
      handleClose();
    } catch (error) {
      showNotification({
        type: 'error',
        title: 'Error',
        text: 'Action failed'
      });
    }
  };

  // Don't render if not visible
  if (!state.ui.showMyComponent) return null;

  return (
    <AnimatePresence>
      <Modal
        initial={{ opacity: 0, scale: 0.9 }}
        animate={{ opacity: 1, scale: 1 }}
        exit={{ opacity: 0, scale: 0.9 }}
        transition={{ duration: 0.2 }}
      >
        <Header>
          <h2>My Component</h2>
          <button onClick={handleClose}>
            <FaTimes />
          </button>
        </Header>

        <div>
          {/* Component content */}
          {data ? (
            <div>Data loaded: {JSON.stringify(data)}</div>
          ) : (
            <div>Loading...</div>
          )}
        </div>
      </Modal>
    </AnimatePresence>
  );
}

export default MyComponent;
```

### Component Styles

```javascript
// components/MyComponent/styles.js
import styled from 'styled-components';

export const Container = styled.div`
  background: ${({ theme }) => theme.colors.background.primary};
  border-radius: ${({ theme }) => theme.borderRadius.lg};
  padding: ${({ theme }) => theme.spacing[4]};
  box-shadow: ${({ theme }) => theme.shadows.md};

  /* Responsive design */
  @media (max-width: ${({ theme }) => theme.breakpoints.sm}) {
    padding: ${({ theme }) => theme.spacing[2]};
  }
`;

export const Grid = styled.div`
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: ${({ theme }) => theme.spacing[4]};
`;

export const Card = styled.div`
  background: ${({ theme }) => theme.colors.background.secondary};
  border-radius: ${({ theme }) => theme.borderRadius.md};
  padding: ${({ theme }) => theme.spacing[4]};
  border: 1px solid ${({ theme }) => theme.colors.border};

  &:hover {
    border-color: ${({ theme }) => theme.colors.primary};
    box-shadow: 0 4px 12px ${({ theme }) => theme.colors.primaryGlow};
  }
`;
```

## 🎨 Styling & Themes

### Using the Theme System

```jsx
import styled from 'styled-components';

const Button = styled.button`
  background: ${({ theme }) => theme.colors.primary};
  color: white;
  padding: ${({ theme }) => theme.spacing[3]} ${({ theme }) => theme.spacing[6]};
  border-radius: ${({ theme }) => theme.borderRadius.base};
  border: none;
  font-weight: ${({ theme }) => theme.typography.fontWeight.medium};

  &:hover {
    background: ${({ theme }) => theme.colors.primaryDark};
    transform: translateY(-1px);
    box-shadow: ${({ theme }) => theme.shadows.md};
  }

  /* Theme variants */
  ${({ variant, theme }) =>
    variant === 'secondary' && `
      background: ${theme.colors.secondary};
      &:hover {
        background: ${theme.colors.secondaryDark};
      }
    `
  }
`;

// Usage
<Button variant="secondary">Click me</Button>
```

### Creating Custom Themes

```javascript
// styles/customTheme.js
export const customTheme = {
  colors: {
    primary: '#ff6b6b',
    secondary: '#4ecdc4',
    background: {
      primary: 'rgba(10, 10, 10, 0.95)',
      secondary: 'rgba(20, 20, 20, 0.95)',
    }
  },
  // ... other theme properties
};
```

### Dark/Light Mode Support

```jsx
import { ThemeProvider } from 'styled-components';
import { helixTheme, lightTheme } from '../styles/theme';

function App() {
  const [isDark, setIsDark] = useState(true);

  return (
    <ThemeProvider theme={isDark ? helixTheme : lightTheme}>
      <AppContent />
    </ThemeProvider>
  );
}
```

## 🔗 FiveM Integration

### Using FiveM Bridge

```javascript
// utils/fiveMBridge.js usage
import { fiveMBridge } from '../utils/fiveMBridge';

// Send data to server
const sendData = async () => {
  try {
    const result = await fiveMBridge.sendData('myEvent', {
      action: 'doSomething',
      data: { key: 'value' }
    });
    console.log('Result:', result);
  } catch (error) {
    console.error('Failed to send data:', error);
  }
};

// Receive data from server
useEffect(() => {
  const handleData = (data) => {
    console.log('Received data:', data);
    // Update component state
  };

  fiveMBridge.on('myEvent', handleData);

  return () => {
    fiveMBridge.off('myEvent', handleData);
  };
}, []);
```

### NUI Callbacks

```javascript
// Register NUI callback
fiveMBridge.registerNUICallback('getPlayerData', async (data, cb) => {
  try {
    const playerData = await getPlayerData(data.playerId);
    cb({ success: true, data: playerData });
  } catch (error) {
    cb({ success: false, error: error.message });
  }
});

// Call from client Lua
RegisterNUICallback('getPlayerData', function(data, cb)
  -- Handle callback in Lua
  cb({ success = true, data = playerData })
end)
```

### CEF Communication

```javascript
// Send to CEF
fiveMBridge.sendData('showUI', {
  component: 'MyComponent',
  props: { message: 'Hello!' }
});

// Listen in React component
useEffect(() => {
  const handleShowUI = (data) => {
    if (data.component === 'MyComponent') {
      setMessage(data.props.message);
      setVisible(true);
    }
  };

  fiveMBridge.on('showUI', handleShowUI);

  return () => {
    fiveMBridge.off('showUI', handleShowUI);
  };
}, []);
```

## 🎣 Hooks & Utilities

### Custom Hooks

```javascript
// hooks/usePlayer.js
import { useState, useEffect } from 'react';
import { useHelix } from '../context/HelixContext';
import { fiveMBridge } from '../utils/fiveMBridge';

export function usePlayer() {
  const { state, actions } = useHelix();
  const [playerData, setPlayerData] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    loadPlayerData();
  }, []);

  const loadPlayerData = async () => {
    try {
      setLoading(true);
      const data = await fiveMBridge.getPlayerData();
      setPlayerData(data);
      actions.setPlayerData(data);
    } catch (error) {
      console.error('Failed to load player data:', error);
    } finally {
      setLoading(false);
    }
  };

  const updatePlayerData = async (updates) => {
    try {
      await fiveMBridge.sendData('updatePlayer', updates);
      await loadPlayerData(); // Refresh data
    } catch (error) {
      console.error('Failed to update player:', error);
    }
  };

  return {
    playerData,
    loading,
    updatePlayerData,
    refresh: loadPlayerData
  };
}
```

```javascript
// hooks/useNotifications.js
import { useCallback } from 'react';
import { useHelix } from '../context/HelixContext';

export function useNotifications() {
  const { actions } = useHelix();

  const showNotification = useCallback((config) => {
    actions.showNotification({
      duration: 5000,
      position: 'top-right',
      ...config
    });
  }, [actions]);

  const showSuccess = useCallback((title, text) => {
    showNotification({
      type: 'success',
      title,
      text
    });
  }, [showNotification]);

  const showError = useCallback((title, text) => {
    showNotification({
      type: 'error',
      title,
      text,
      duration: 7000
    });
  }, [showNotification]);

  const showWarning = useCallback((title, text) => {
    showNotification({
      type: 'warning',
      title,
      text
    });
  }, [showNotification]);

  return {
    showNotification,
    showSuccess,
    showError,
    showWarning
  };
}
```

### Utility Functions

```javascript
// utils/formatters.js
export const formatCurrency = (amount) => {
  return new Intl.NumberFormat('en-US', {
    style: 'currency',
    currency: 'USD'
  }).format(amount);
};

export const formatNumber = (num) => {
  return new Intl.NumberFormat('en-US').format(num);
};

export const formatTime = (seconds) => {
  const hours = Math.floor(seconds / 3600);
  const minutes = Math.floor((seconds % 3600) / 60);
  const secs = seconds % 60;

  if (hours > 0) {
    return `${hours}:${minutes.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}`;
  }
  return `${minutes}:${secs.toString().padStart(2, '0')}`;
};

export const truncateText = (text, maxLength) => {
  if (text.length <= maxLength) return text;
  return text.substring(0, maxLength) + '...';
};
```

## 📦 Publishing Addons

### Creating a Sellable Addon

1. **Create Component Structure**
   ```
   my-addon/
   ├── src/
   │   ├── components/
   │   │   └── MyAddon/
   │   │       ├── index.jsx
   │   │       ├── styles.js
   │   │       └── hooks.js
   │   ├── utils/
   │   └── index.js (entry point)
   ├── package.json
   └── README.md
   ```

2. **Export Component**
   ```javascript
   // src/index.js
   export { default as MyAddon } from './components/MyAddon';
   export { default as MyAddonHook } from './components/MyAddon/hooks';
   ```

3. **Create Package**
   ```json
   // package.json
   {
     "name": "helix-my-addon",
     "version": "1.0.0",
     "description": "My awesome Helix-Core addon",
     "main": "dist/index.js",
     "scripts": {
       "build": "webpack --mode=production",
       "dev": "webpack --mode=development --watch"
     },
     "peerDependencies": {
       "helix-core": "^1.0.0"
     }
   }
   ```

4. **Integration Instructions**
   ```javascript
   // In your resource's client script
   import { MyAddon } from 'helix-my-addon';

   // Register with Helix-Core
   exports['helix-core']:registerAddon('myAddon', MyAddon);
   ```

### Addon Best Practices

- **Modular Design**: Keep components focused and reusable
- **Type Safety**: Use TypeScript for better development experience
- **Documentation**: Provide clear usage examples
- **Testing**: Include unit tests
- **Performance**: Optimize renders and avoid unnecessary updates
- **Accessibility**: Support keyboard navigation and screen readers

## 💡 Best Practices

### Performance Optimization

```jsx
// Use React.memo for expensive components
const MyComponent = React.memo(({ data, onChange }) => {
  return (
    <div>
      {data.map(item => (
        <Item key={item.id} item={item} onChange={onChange} />
      ))}
    </div>
  );
});

// Use useMemo for expensive calculations
const filteredItems = useMemo(() => {
  return items.filter(item => item.active);
}, [items]);

// Use useCallback for event handlers
const handleClick = useCallback(() => {
  doSomething();
}, []); // Empty dependency array if no dependencies
```

### State Management

```jsx
// Prefer local state for component-specific data
function MyComponent() {
  const [localState, setLocalState] = useState('');

  // Use Helix context for global state
  const { state, actions } = useHelix();
}
```

### Error Boundaries

```jsx
class ErrorBoundary extends React.Component {
  constructor(props) {
    super(props);
    this.state = { hasError: false };
  }

  static getDerivedStateFromError(error) {
    return { hasError: true };
  }

  componentDidCatch(error, errorInfo) {
    console.error('Component error:', error, errorInfo);
    // Send error to logging service
  }

  render() {
    if (this.state.hasError) {
      return <div>Something went wrong. Please refresh.</div>;
    }

    return this.props.children;
  }
}

// Usage
<ErrorBoundary>
  <MyComponent />
</ErrorBoundary>
```

### Accessibility

```jsx
// Use semantic HTML
<button
  onClick={handleClick}
  aria-label="Close dialog"
  disabled={loading}
>
  {loading ? 'Loading...' : 'Close'}
</button>

// Support keyboard navigation
const handleKeyDown = (event) => {
  if (event.key === 'Enter' || event.key === ' ') {
    handleClick();
  }
};

<div
  tabIndex={0}
  onKeyDown={handleKeyDown}
  onClick={handleClick}
  role="button"
  aria-pressed={isActive}
>
  Clickable area
</div>
```

## 📝 Examples

### Complete Inventory Addon

```jsx
// components/Inventory/index.jsx
import React, { useState, useEffect } from 'react';
import styled from 'styled-components';
import { motion } from 'framer-motion';
import { FaSearch, FaBox } from 'react-icons/fa';
import { useHelix } from '../../context/HelixContext';
import { useNotifications } from '../../hooks/useNotifications';

const InventoryGrid = styled.div`
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(120px, 1fr));
  gap: 1rem;
  padding: 1rem;
`;

const ItemCard = styled(motion.div)`
  background: ${({ theme }) => theme.colors.background.secondary};
  border-radius: 0.5rem;
  padding: 1rem;
  text-align: center;
  cursor: pointer;

  &:hover {
    background: ${({ theme }) => theme.colors.background.tertiary};
  }
`;

function Inventory() {
  const { state } = useHelix();
  const { showNotification } = useNotifications();
  const [inventory, setInventory] = useState([]);
  const [searchTerm, setSearchTerm] = useState('');

  useEffect(() => {
    // Load inventory from Helix-Core
    if (state.player.inventory) {
      setInventory(state.player.inventory);
    }
  }, [state.player.inventory]);

  const filteredItems = inventory.filter(item =>
    item.label.toLowerCase().includes(searchTerm.toLowerCase())
  );

  const handleUseItem = (item) => {
    // Use item through Helix-Core
    exports['helix-core'].UseItem(state.player.id, item.name, 1);
    showNotification({
      type: 'success',
      title: 'Item Used',
      text: `Used ${item.label}`
    });
  };

  if (!state.ui.showInventory) return null;

  return (
    <motion.div
      initial={{ opacity: 0 }}
      animate={{ opacity: 1 }}
      exit={{ opacity: 0 }}
    >
      <div>
        <input
          type="text"
          placeholder="Search items..."
          value={searchTerm}
          onChange={(e) => setSearchTerm(e.target.value)}
        />
      </div>

      <InventoryGrid>
        {filteredItems.map((item, index) => (
          <ItemCard
            key={item.name}
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: index * 0.05 }}
            onClick={() => handleUseItem(item)}
          >
            <FaBox size={32} />
            <div>{item.label}</div>
            <div>x{item.amount}</div>
          </ItemCard>
        ))}
      </InventoryGrid>
    </motion.div>
  );
}

export default Inventory;
```

### Custom Hook Example

```javascript
// hooks/useInventory.js
import { useState, useEffect, useCallback } from 'react';
import { useHelix } from '../context/HelixContext';
import { fiveMBridge } from '../utils/fiveMBridge';

export function useInventory() {
  const { state, actions } = useHelix();
  const [inventory, setInventory] = useState([]);
  const [loading, setLoading] = useState(false);

  const loadInventory = useCallback(async () => {
    setLoading(true);
    try {
      const data = await fiveMBridge.getInventory();
      setInventory(data);
      actions.updatePlayerInventory(data);
    } catch (error) {
      console.error('Failed to load inventory:', error);
    } finally {
      setLoading(false);
    }
  }, [actions]);

  const addItem = useCallback(async (itemName, amount) => {
    try {
      const success = await fiveMBridge.sendData('addItem', { itemName, amount });
      if (success) {
        await loadInventory(); // Refresh
      }
      return success;
    } catch (error) {
      console.error('Failed to add item:', error);
      return false;
    }
  }, [loadInventory]);

  const removeItem = useCallback(async (itemName, amount) => {
    try {
      const success = await fiveMBridge.sendData('removeItem', { itemName, amount });
      if (success) {
        await loadInventory(); // Refresh
      }
      return success;
    } catch (error) {
      console.error('Failed to remove item:', error);
      return false;
    }
  }, [loadInventory]);

  const useItem = useCallback(async (itemName) => {
    return await fiveMBridge.useItem(itemName, 1);
  }, []);

  useEffect(() => {
    loadInventory();
  }, [loadInventory]);

  return {
    inventory,
    loading,
    loadInventory,
    addItem,
    removeItem,
    useItem
  };
}
```

---

**Happy React development with Helix-Core! 🚀**

For more examples and advanced patterns, check the `/examples` directory and join our Discord community.
