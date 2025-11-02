import React from 'react';
import { createRoot } from 'react-dom/client';
import { ThemeProvider } from 'styled-components';
import { BrowserRouter } from 'react-router-dom';
import { motion } from 'framer-motion';

// Helix-Core Components
import App from './App';
import { HelixProvider } from './context/HelixContext';
import { NotificationProvider } from './context/NotificationContext';
import { globalStyles } from './styles/globalStyles';
import { helixTheme } from './styles/theme';

// FiveM Bridge
import { FiveMBridge } from './utils/fiveMBridge';

// Global Styles
import './styles/main.css';

// Initialize FiveM Bridge
const fiveMBridge = new FiveMBridge();

// Create global styles
const GlobalStyles = globalStyles;

// Main App Component
function HelixApp() {
  React.useEffect(() => {
    // Hide loading spinner
    document.body.classList.add('loaded');

    // Initialize FiveM bridge
    fiveMBridge.init();

    // Listen for NUI messages
    window.addEventListener('message', (event) => {
      fiveMBridge.handleMessage(event.data);
    });

    // Cleanup on unmount
    return () => {
      window.removeEventListener('message', fiveMBridge.handleMessage);
    };
  }, []);

  return (
    <ThemeProvider theme={helixTheme}>
      <GlobalStyles />
      <BrowserRouter>
        <HelixProvider>
          <NotificationProvider>
            <motion.div
              initial={{ opacity: 0 }}
              animate={{ opacity: 1 }}
              transition={{ duration: 0.3 }}
            >
              <App />
            </motion.div>
          </NotificationProvider>
        </HelixProvider>
      </BrowserRouter>
    </ThemeProvider>
  );
}

// Mount React App
const container = document.getElementById('root');
const root = createRoot(container);

root.render(
  <React.StrictMode>
    <HelixApp />
  </React.StrictMode>
);

// Hot Module Replacement for development
if (module.hot) {
  module.hot.accept('./App', () => {
    const NextApp = require('./App').default;
    root.render(
      <React.StrictMode>
        <ThemeProvider theme={helixTheme}>
          <GlobalStyles />
          <BrowserRouter>
            <HelixProvider>
              <NotificationProvider>
                <motion.div
                  initial={{ opacity: 0 }}
                  animate={{ opacity: 1 }}
                  transition={{ duration: 0.3 }}
                >
                  <NextApp />
                </motion.div>
              </NotificationProvider>
            </HelixProvider>
          </BrowserRouter>
        </ThemeProvider>
      </React.StrictMode>
    );
  });
}

// Export for external use
export { fiveMBridge, HelixApp };
export default HelixApp;
