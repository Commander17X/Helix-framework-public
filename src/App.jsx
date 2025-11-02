import React, { Suspense, lazy } from 'react';
import styled from 'styled-components';

// Lazy load components for better performance
const Inventory = lazy(() => import('./components/Inventory'));
const Shops = lazy(() => import('./components/Shops'));
const Vehicles = lazy(() => import('./components/Vehicles'));
const Housing = lazy(() => import('./components/Housing'));
const Staff = lazy(() => import('./components/Staff'));
const Notifications = lazy(() => import('./components/Notifications'));
const RadialMenu = lazy(() => import('./components/RadialMenu'));
const Progress = lazy(() => import('./components/Progress'));
const TextUI = lazy(() => import('./components/TextUI'));
const ContextMenu = lazy(() => import('./components/ContextMenu'));
const SkillCheck = lazy(() => import('./components/SkillCheck'));
const ActionPanel = lazy(() => import('./components/ActionPanel'));
const NPCDialog = lazy(() => import('./components/NPCDialog'));

// Styled Components
const AppContainer = styled.div`
  position: fixed;
  top: 0;
  left: 0;
  width: 100vw;
  height: 100vh;
  pointer-events: none;
  z-index: 9999;
`;

const LoadingFallback = styled.div`
  position: fixed;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -50%);
  color: ${({ theme }) => theme.colors.primary};
  font-size: 18px;
  font-weight: 500;
  text-align: center;
  pointer-events: none;
`;

// Main App Component
function App() {
  return (
    <AppContainer>
      <Suspense fallback={<LoadingFallback>Loading...</LoadingFallback>}>
        {/* Core UI Components - Always loaded */}
        <Notifications />
        <TextUI />
        <Progress />

        {/* Dynamic Components - Loaded on demand */}
        <Inventory />
        <Shops />
        <Vehicles />
        <Housing />
        <Staff />

        {/* Interactive Components */}
        <RadialMenu />
        <ContextMenu />
        <SkillCheck />
        <ActionPanel />
        <NPCDialog />
      </Suspense>
    </AppContainer>
  );
}

export default App;
