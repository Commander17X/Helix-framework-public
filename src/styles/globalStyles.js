import { createGlobalStyle } from 'styled-components';

export const globalStyles = createGlobalStyle`
  /* CSS Reset and Base Styles */
  *, *::before, *::after {
    box-sizing: border-box;
    margin: 0;
    padding: 0;
  }

  /* Font Loading Optimization */
  @font-face {
    font-family: 'Inter';
    font-style: normal;
    font-weight: 300;
    font-display: swap;
    src: url('https://fonts.gstatic.com/s/inter/v12/UcCO3FwrK3iLTeHuS_fvQtMwCp50KnMw2boKoduKmMEVuLyfAZ9hiJ-Ek-_EeA.woff2') format('woff2');
  }

  @font-face {
    font-family: 'Inter';
    font-style: normal;
    font-weight: 400;
    font-display: swap;
    src: url('https://fonts.gstatic.com/s/inter/v12/UcCO3FwrK3iLTeHuS_fvQtMwCp50KnMw2boKoduKmMEVuI6fAZ9hiJ-Ek-_EeA.woff2') format('woff2');
  }

  @font-face {
    font-family: 'Inter';
    font-style: normal;
    font-weight: 500;
    font-display: swap;
    src: url('https://fonts.gstatic.com/s/inter/v12/UcCO3FwrK3iLTeHuS_fvQtMwCp50KnMw2boKoduKmMEVuGKYAZ9hiJ-Ek-_EeA.woff2') format('woff2');
  }

  @font-face {
    font-family: 'Inter';
    font-style: normal;
    font-weight: 600;
    font-display: swap;
    src: url('https://fonts.gstatic.com/s/inter/v12/UcCO3FwrK3iLTeHuS_fvQtMwCp50KnMw2boKoduKmMEVuI6fAZ9hiA.woff2') format('woff2');
  }

  /* Base HTML and Body Styles */
  html {
    font-size: 16px;
    line-height: 1.5;
    -webkit-text-size-adjust: 100%;
    -moz-tab-size: 4;
    tab-size: 4;
    font-feature-settings: normal;
    font-variation-settings: normal;
  }

  body {
    font-family: ${({ theme }) => theme.typography.fontFamily.primary};
    font-size: ${({ theme }) => theme.typography.fontSize.base};
    font-weight: ${({ theme }) => theme.typography.fontWeight.normal};
    line-height: ${({ theme }) => theme.typography.lineHeight.normal};
    color: ${({ theme }) => theme.colors.text.primary};
    background: transparent;
    -webkit-font-smoothing: antialiased;
    -moz-osx-font-smoothing: grayscale;
    text-rendering: optimizeLegibility;
  }

  /* Remove default margins and paddings */
  h1, h2, h3, h4, h5, h6, p, blockquote, pre, dl, dd, ol, ul, figure {
    margin: 0;
  }

  /* Heading styles */
  h1, h2, h3, h4, h5, h6 {
    font-weight: ${({ theme }) => theme.typography.fontWeight.semibold};
    line-height: ${({ theme }) => theme.typography.lineHeight.tight};
    color: ${({ theme }) => theme.colors.text.primary};
  }

  h1 { font-size: ${({ theme }) => theme.typography.fontSize['4xl']}; }
  h2 { font-size: ${({ theme }) => theme.typography.fontSize['3xl']}; }
  h3 { font-size: ${({ theme }) => theme.typography.fontSize['2xl']}; }
  h4 { font-size: ${({ theme }) => theme.typography.fontSize.xl}; }
  h5 { font-size: ${({ theme }) => theme.typography.fontSize.lg}; }
  h6 { font-size: ${({ theme }) => theme.typography.fontSize.base}; }

  /* Link styles */
  a {
    color: ${({ theme }) => theme.colors.primary};
    text-decoration: none;
    transition: color ${({ theme }) => theme.animations.duration.fast} ${({ theme }) => theme.animations.easing.out};

    &:hover {
      color: ${({ theme }) => theme.colors.primaryLight};
      text-decoration: underline;
    }

    &:focus {
      outline: 2px solid ${({ theme }) => theme.colors.primary};
      outline-offset: 2px;
    }
  }

  /* Button reset */
  button {
    background: none;
    border: none;
    padding: 0;
    margin: 0;
    font: inherit;
    color: inherit;
    cursor: pointer;
    outline: none;
    appearance: none;
    -webkit-appearance: none;
  }

  /* Input styles */
  input, textarea, select {
    font: inherit;
    color: inherit;
    background: ${({ theme }) => theme.colors.background.secondary};
    border: 1px solid ${({ theme }) => theme.colors.border};
    border-radius: ${({ theme }) => theme.borderRadius.base};
    padding: ${({ theme }) => theme.spacing[3]} ${({ theme }) => theme.spacing[4]};
    transition: all ${({ theme }) => theme.animations.duration.fast} ${({ theme }) => theme.animations.easing.out};

    &:focus {
      outline: none;
      border-color: ${({ theme }) => theme.colors.primary};
      box-shadow: 0 0 0 3px ${({ theme }) => theme.colors.primaryGlow};
    }

    &::placeholder {
      color: ${({ theme }) => theme.colors.text.muted};
    }
  }

  /* List styles */
  ul, ol {
    padding-left: ${({ theme }) => theme.spacing[6]};
  }

  /* Image optimization */
  img {
    max-width: 100%;
    height: auto;
    display: block;
  }

  /* Scrollbar styling */
  ::-webkit-scrollbar {
    width: 8px;
    height: 8px;
  }

  ::-webkit-scrollbar-track {
    background: ${({ theme }) => theme.colors.background.secondary};
    border-radius: ${({ theme }) => theme.borderRadius.base};
  }

  ::-webkit-scrollbar-thumb {
    background: ${({ theme }) => theme.colors.border};
    border-radius: ${({ theme }) => theme.borderRadius.base};

    &:hover {
      background: ${({ theme }) => theme.colors.borderLight};
    }
  }

  /* Selection styling */
  ::selection {
    background: ${({ theme }) => theme.colors.primary};
    color: #000000;
  }

  /* Focus visible for accessibility */
  .focus-visible:focus-visible {
    outline: 2px solid ${({ theme }) => theme.colors.primary};
    outline-offset: 2px;
  }

  /* Utility classes for animations */
  .animate-fade-in {
    animation: fadeIn ${({ theme }) => theme.animations.duration.base} ${({ theme }) => theme.animations.easing.out} forwards;
  }

  .animate-slide-up {
    animation: slideUp ${({ theme }) => theme.animations.duration.base} ${({ theme }) => theme.animations.easing.out} forwards;
  }

  .animate-scale-in {
    animation: scaleIn ${({ theme }) => theme.animations.duration.base} ${({ theme }) => theme.animations.easing.bounce} forwards;
  }

  /* Keyframe animations */
  @keyframes fadeIn {
    from {
      opacity: 0;
    }
    to {
      opacity: 1;
    }
  }

  @keyframes slideUp {
    from {
      opacity: 0;
      transform: translateY(20px);
    }
    to {
      opacity: 1;
      transform: translateY(0);
    }
  }

  @keyframes scaleIn {
    from {
      opacity: 0;
      transform: scale(0.9);
    }
    to {
      opacity: 1;
      transform: scale(1);
    }
  }

  /* Glass morphism utility */
  .glass {
    background: ${({ theme }) => theme.colors.glass.background};
    backdrop-filter: blur(16px);
    -webkit-backdrop-filter: blur(16px);
    border: 1px solid ${({ theme }) => theme.colors.glass.border};
    box-shadow: 0 8px 32px ${({ theme }) => theme.colors.glass.shadow};
  }

  /* Glow effect */
  .glow {
    box-shadow: ${({ theme }) => theme.shadows.glow};
  }

  .glow-primary {
    box-shadow: 0 0 20px ${({ theme }) => theme.colors.primaryGlow};
  }

  /* Hide scrollbars for modal-like components */
  .no-scroll {
    overflow: hidden;
  }

  /* Utility for pointer events */
  .pointer-events-none {
    pointer-events: none;
  }

  .pointer-events-auto {
    pointer-events: auto;
  }

  /* Text utilities */
  .text-truncate {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }

  .text-center {
    text-align: center;
  }

  .text-left {
    text-align: left;
  }

  .text-right {
    text-align: right;
  }

  /* Flex utilities */
  .flex {
    display: flex;
  }

  .flex-col {
    flex-direction: column;
  }

  .items-center {
    align-items: center;
  }

  .justify-center {
    justify-content: center;
  }

  .justify-between {
    justify-content: space-between;
  }

  .flex-1 {
    flex: 1;
  }

  /* Grid utilities */
  .grid {
    display: grid;
  }

  .grid-cols-2 {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }

  .grid-cols-3 {
    grid-template-columns: repeat(3, minmax(0, 1fr));
  }

  .gap-4 {
    gap: ${({ theme }) => theme.spacing[4]};
  }

  /* Position utilities */
  .absolute {
    position: absolute;
  }

  .relative {
    position: relative;
  }

  .fixed {
    position: fixed;
  }

  /* Spacing utilities */
  .m-4 { margin: ${({ theme }) => theme.spacing[4]}; }
  .p-4 { padding: ${({ theme }) => theme.spacing[4]}; }

  /* Helix-Core specific styles */
  .helix-ui {
    font-family: ${({ theme }) => theme.typography.fontFamily.primary};
    user-select: none;
    -webkit-user-select: none;
    -moz-user-select: none;
    -ms-user-select: none;
  }

  .helix-ui * {
    box-sizing: border-box;
  }

  /* Notification container */
  #notification-container {
    position: fixed;
    top: ${({ theme }) => theme.spacing[4]};
    right: ${({ theme }) => theme.spacing[4]};
    z-index: ${({ theme }) => theme.zIndex.notification};
    pointer-events: none;
  }

  /* Progress container */
  #progress-container {
    position: fixed;
    bottom: ${({ theme }) => theme.spacing[8]};
    left: 50%;
    transform: translateX(-50%);
    z-index: ${({ theme }) => theme.zIndex.modal};
  }

  /* Text UI container */
  #text-ui-container {
    position: fixed;
    bottom: ${({ theme }) => theme.spacing[12]};
    left: 50%;
    transform: translateX(-50%);
    z-index: ${({ theme }) => theme.zIndex.tooltip};
  }

  /* Disable text selection for UI elements */
  .helix-ui button,
  .helix-ui input,
  .helix-ui textarea,
  .helix-ui select {
    user-select: text;
    -webkit-user-select: text;
    -moz-user-select: text;
    -ms-user-select: text;
  }

  /* Responsive design helpers */
  @media (max-width: ${({ theme }) => theme.breakpoints.sm}) {
    .mobile-hidden {
      display: none !important;
    }

    .mobile-full {
      width: 100% !important;
    }
  }

  /* Print styles */
  @media print {
    body {
      background: white !important;
      color: black !important;
    }

    .no-print {
      display: none !important;
    }
  }
`;
