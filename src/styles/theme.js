// Helix-Core Theme Configuration
export const helixTheme = {
  // Colors
  colors: {
    // Primary colors
    primary: '#00ffc8',
    primaryDark: '#00d4a8',
    primaryLight: '#33ffdb',
    primaryGlow: 'rgba(0, 255, 200, 0.3)',

    // Secondary colors
    secondary: '#ff6b6b',
    secondaryDark: '#ff5252',
    secondaryLight: '#ff8a8a',

    // Background colors
    background: {
      primary: 'rgba(20, 20, 20, 0.95)',
      secondary: 'rgba(30, 30, 30, 0.95)',
      tertiary: 'rgba(40, 40, 40, 0.95)',
      blur: 'rgba(0, 0, 0, 0.8)'
    },

    // Text colors
    text: {
      primary: '#ffffff',
      secondary: '#cccccc',
      tertiary: '#999999',
      muted: '#666666'
    },

    // Status colors
    success: '#00ff88',
    warning: '#ffaa00',
    error: '#ff4444',
    info: '#4488ff',

    // UI element colors
    border: 'rgba(255, 255, 255, 0.1)',
    borderLight: 'rgba(255, 255, 255, 0.2)',
    borderDark: 'rgba(0, 0, 0, 0.3)',

    // Glass effect
    glass: {
      background: 'rgba(255, 255, 255, 0.1)',
      border: 'rgba(255, 255, 255, 0.2)',
      shadow: 'rgba(0, 0, 0, 0.3)'
    }
  },

  // Typography
  typography: {
    fontFamily: {
      primary: "'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif",
      secondary: "'JetBrains Mono', 'Fira Code', monospace"
    },

    fontSize: {
      xs: '0.75rem',    // 12px
      sm: '0.875rem',   // 14px
      base: '1rem',     // 16px
      lg: '1.125rem',   // 18px
      xl: '1.25rem',    // 20px
      '2xl': '1.5rem',  // 24px
      '3xl': '1.875rem', // 30px
      '4xl': '2.25rem', // 36px
      '5xl': '3rem'     // 48px
    },

    fontWeight: {
      light: 300,
      normal: 400,
      medium: 500,
      semibold: 600,
      bold: 700,
      extrabold: 800
    },

    lineHeight: {
      none: 1,
      tight: 1.25,
      snug: 1.375,
      normal: 1.5,
      relaxed: 1.625,
      loose: 2
    }
  },

  // Spacing
  spacing: {
    0: '0',
    1: '0.25rem',   // 4px
    2: '0.5rem',    // 8px
    3: '0.75rem',   // 12px
    4: '1rem',      // 16px
    5: '1.25rem',   // 20px
    6: '1.5rem',    // 24px
    8: '2rem',      // 32px
    10: '2.5rem',   // 40px
    12: '3rem',     // 48px
    16: '4rem',     // 64px
    20: '5rem',     // 80px
    24: '6rem'      // 96px
  },

  // Border radius
  borderRadius: {
    none: '0',
    sm: '0.125rem',  // 2px
    base: '0.25rem', // 4px
    md: '0.375rem',  // 6px
    lg: '0.5rem',    // 8px
    xl: '0.75rem',   // 12px
    '2xl': '1rem',   // 16px
    '3xl': '1.5rem', // 24px
    full: '9999px'
  },

  // Shadows
  shadows: {
    sm: '0 1px 2px 0 rgba(0, 0, 0, 0.05)',
    base: '0 1px 3px 0 rgba(0, 0, 0, 0.1), 0 1px 2px 0 rgba(0, 0, 0, 0.06)',
    md: '0 4px 6px -1px rgba(0, 0, 0, 0.1), 0 2px 4px -1px rgba(0, 0, 0, 0.06)',
    lg: '0 10px 15px -3px rgba(0, 0, 0, 0.1), 0 4px 6px -2px rgba(0, 0, 0, 0.05)',
    xl: '0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 10px 10px -5px rgba(0, 0, 0, 0.04)',
    glow: `0 0 20px ${this?.colors?.primaryGlow || 'rgba(0, 255, 200, 0.3)'}`,
    inner: 'inset 0 2px 4px 0 rgba(0, 0, 0, 0.06)'
  },

  // Animations
  animations: {
    duration: {
      fast: '150ms',
      base: '300ms',
      slow: '500ms'
    },

    easing: {
      linear: 'linear',
      in: 'ease-in',
      out: 'ease-out',
      inOut: 'ease-in-out',
      bounce: 'cubic-bezier(0.68, -0.55, 0.265, 1.55)'
    }
  },

  // Breakpoints
  breakpoints: {
    sm: '640px',
    md: '768px',
    lg: '1024px',
    xl: '1280px',
    '2xl': '1536px'
  },

  // Z-index layers
  zIndex: {
    base: 0,
    dropdown: 1000,
    sticky: 1020,
    fixed: 1030,
    modal: 1040,
    popover: 1050,
    tooltip: 1060,
    notification: 1070,
    overlay: 1080
  },

  // Component specific themes
  components: {
    button: {
      variants: {
        primary: {
          background: 'linear-gradient(135deg, #00ffc8 0%, #00d4a8 100%)',
          color: '#000000',
          border: 'none',
          hover: {
            background: 'linear-gradient(135deg, #00d4a8 0%, #00b894 100%)',
            transform: 'translateY(-1px)',
            boxShadow: '0 4px 12px rgba(0, 255, 200, 0.3)'
          }
        },
        secondary: {
          background: 'rgba(255, 255, 255, 0.1)',
          color: '#ffffff',
          border: '1px solid rgba(255, 255, 255, 0.2)',
          hover: {
            background: 'rgba(255, 255, 255, 0.2)',
            borderColor: 'rgba(255, 255, 255, 0.3)'
          }
        }
      }
    },

    input: {
      background: 'rgba(0, 0, 0, 0.3)',
      border: '1px solid rgba(255, 255, 255, 0.1)',
      color: '#ffffff',
      focus: {
        borderColor: '#00ffc8',
        boxShadow: '0 0 0 2px rgba(0, 255, 200, 0.2)'
      }
    },

    card: {
      background: 'rgba(20, 20, 20, 0.95)',
      border: '1px solid rgba(255, 255, 255, 0.1)',
      borderRadius: '0.5rem',
      boxShadow: '0 4px 6px -1px rgba(0, 0, 0, 0.1)'
    },

    modal: {
      overlay: 'rgba(0, 0, 0, 0.8)',
      background: 'rgba(20, 20, 20, 0.95)',
      border: '1px solid rgba(255, 255, 255, 0.1)',
      borderRadius: '0.75rem'
    }
  }
};

// Export light theme variant
export const lightTheme = {
  ...helixTheme,
  colors: {
    ...helixTheme.colors,
    background: {
      primary: 'rgba(255, 255, 255, 0.95)',
      secondary: 'rgba(250, 250, 250, 0.95)',
      tertiary: 'rgba(240, 240, 240, 0.95)',
      blur: 'rgba(255, 255, 255, 0.9)'
    },
    text: {
      primary: '#000000',
      secondary: '#333333',
      tertiary: '#666666',
      muted: '#999999'
    },
    border: 'rgba(0, 0, 0, 0.1)',
    borderLight: 'rgba(0, 0, 0, 0.05)',
    borderDark: 'rgba(0, 0, 0, 0.2)'
  }
};

// Export minimal theme
export const minimalTheme = {
  ...helixTheme,
  colors: {
    ...helixTheme.colors,
    background: {
      primary: 'rgba(0, 0, 0, 0.9)',
      secondary: 'rgba(0, 0, 0, 0.9)',
      tertiary: 'rgba(0, 0, 0, 0.9)',
      blur: 'rgba(0, 0, 0, 0.95)'
    }
  },
  borderRadius: {
    ...helixTheme.borderRadius,
    base: '0',
    md: '0',
    lg: '0',
    xl: '0'
  }
};
