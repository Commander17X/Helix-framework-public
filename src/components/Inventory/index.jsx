import React, { useState, useEffect, useCallback } from 'react';
import styled from 'styled-components';
import { motion, AnimatePresence } from 'framer-motion';
import { FaTimes, FaSearch, FaBox, FaWeightHanging, FaDollarSign, FaHandPaper } from 'react-icons/fa';
import { useHelix } from '../../context/HelixContext';
import { fiveMBridge } from '../../utils/fiveMBridge';

// Styled Components
const InventoryContainer = styled(motion.div)`
  position: fixed;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -50%);
  width: 90vw;
  max-width: 1200px;
  height: 80vh;
  max-height: 800px;
  background: ${({ theme }) => theme.colors.background.primary};
  border: 1px solid ${({ theme }) => theme.colors.border};
  border-radius: ${({ theme }) => theme.borderRadius.xl};
  box-shadow: ${({ theme }) => theme.shadows.xl};
  z-index: ${({ theme }) => theme.zIndex.modal};
  display: flex;
  flex-direction: column;
  pointer-events: auto;
  backdrop-filter: blur(20px);
  -webkit-backdrop-filter: blur(20px);
`;

const InventoryHeader = styled.div`
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: ${({ theme }) => theme.spacing[6]};
  border-bottom: 1px solid ${({ theme }) => theme.colors.border};
  background: ${({ theme }) => theme.colors.background.secondary};
  border-radius: ${({ theme }) => theme.borderRadius.xl} ${({ theme }) => theme.borderRadius.xl} 0 0;
`;

const HeaderTitle = styled.h2`
  color: ${({ theme }) => theme.colors.text.primary};
  font-size: ${({ theme }) => theme.typography.fontSize['2xl']};
  font-weight: ${({ theme }) => theme.typography.fontWeight.bold};
  margin: 0;
`;

const CloseButton = styled.button`
  background: none;
  border: none;
  color: ${({ theme }) => theme.colors.text.secondary};
  font-size: ${({ theme }) => theme.typography.fontSize.xl};
  cursor: pointer;
  padding: ${({ theme }) => theme.spacing[2]};
  border-radius: ${({ theme }) => theme.borderRadius.base};
  transition: all ${({ theme }) => theme.animations.duration.fast};

  &:hover {
    background: ${({ theme }) => theme.colors.background.tertiary};
    color: ${({ theme }) => theme.colors.text.primary};
  }
`;

const InventoryContent = styled.div`
  display: flex;
  flex: 1;
  overflow: hidden;
`;

const InventorySidebar = styled.div`
  width: 300px;
  border-right: 1px solid ${({ theme }) => theme.colors.border};
  background: ${({ theme }) => theme.colors.background.secondary};
  display: flex;
  flex-direction: column;
`;

const SearchContainer = styled.div`
  padding: ${({ theme }) => theme.spacing[4]};
  border-bottom: 1px solid ${({ theme }) => theme.colors.border};
`;

const SearchInput = styled.div`
  position: relative;

  input {
    width: 100%;
    padding: ${({ theme }) => theme.spacing[3]} ${({ theme }) => theme.spacing[3]} ${({ theme }) => theme.spacing[3]} ${({ theme }) => theme.spacing[10]};
    background: ${({ theme }) => theme.colors.background.primary};
    border: 1px solid ${({ theme }) => theme.colors.border};
    border-radius: ${({ theme }) => theme.borderRadius.base};
    color: ${({ theme }) => theme.colors.text.primary};
    font-size: ${({ theme }) => theme.typography.fontSize.base};

    &:focus {
      border-color: ${({ theme }) => theme.colors.primary};
      box-shadow: 0 0 0 2px ${({ theme }) => theme.colors.primaryGlow};
    }
  }

  svg {
    position: absolute;
    left: ${({ theme }) => theme.spacing[3]};
    top: 50%;
    transform: translateY(-50%);
    color: ${({ theme }) => theme.colors.text.muted};
    font-size: ${({ theme }) => theme.typography.fontSize.lg};
  }
`;

const CategoriesList = styled.div`
  flex: 1;
  overflow-y: auto;
`;

const CategoryButton = styled.button`
  width: 100%;
  padding: ${({ theme }) => theme.spacing[4]};
  text-align: left;
  background: none;
  border: none;
  color: ${({ theme, active }) => active ? theme.colors.primary : theme.colors.text.primary};
  font-size: ${({ theme }) => theme.typography.fontSize.base};
  font-weight: ${({ active }) => active ? 600 : 400};
  cursor: pointer;
  transition: all ${({ theme }) => theme.animations.duration.fast};
  border-left: 3px solid ${({ theme, active }) => active ? theme.colors.primary : 'transparent'};

  &:hover {
    background: ${({ theme }) => theme.colors.background.tertiary};
    color: ${({ theme }) => theme.colors.primary};
  }
`;

const InventoryMain = styled.div`
  flex: 1;
  display: flex;
  flex-direction: column;
`;

const InventoryGrid = styled.div`
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(120px, 1fr));
  gap: ${({ theme }) => theme.spacing[4]};
  padding: ${({ theme }) => theme.spacing[6]};
  flex: 1;
  overflow-y: auto;
`;

const InventoryItem = styled(motion.div)`
  background: ${({ theme }) => theme.colors.background.secondary};
  border: 1px solid ${({ theme }) => theme.colors.border};
  border-radius: ${({ theme }) => theme.borderRadius.lg};
  padding: ${({ theme }) => theme.spacing[4]};
  cursor: pointer;
  transition: all ${({ theme }) => theme.animations.duration.fast};
  display: flex;
  flex-direction: column;
  align-items: center;
  text-align: center;
  position: relative;

  &:hover {
    border-color: ${({ theme }) => theme.colors.primary};
    box-shadow: 0 4px 12px ${({ theme }) => theme.colors.primaryGlow};
    transform: translateY(-2px);
  }

  ${props => props.selected && `
    border-color: ${props.theme.colors.primary};
    box-shadow: 0 0 0 2px ${props.theme.colors.primaryGlow};
  `}
`;

const ItemIcon = styled.div`
  width: 48px;
  height: 48px;
  background: ${({ theme }) => theme.colors.background.tertiary};
  border-radius: ${({ theme }) => theme.borderRadius.base};
  display: flex;
  align-items: center;
  justify-content: center;
  margin-bottom: ${({ theme }) => theme.spacing[3]};
  font-size: 24px;
  color: ${({ theme }) => theme.colors.primary};
`;

const ItemName = styled.div`
  font-size: ${({ theme }) => theme.typography.fontSize.sm};
  font-weight: ${({ theme }) => theme.typography.fontWeight.medium};
  color: ${({ theme }) => theme.colors.text.primary};
  margin-bottom: ${({ theme }) => theme.spacing[1]};
  word-break: break-word;
`;

const ItemQuantity = styled.div`
  font-size: ${({ theme }) => theme.typography.fontSize.xs};
  color: ${({ theme }) => theme.colors.primary};
  font-weight: ${({ theme }) => theme.typography.fontWeight.semibold};
  background: ${({ theme }) => theme.colors.primary}20;
  padding: 2px 6px;
  border-radius: ${({ theme }) => theme.borderRadius.sm};
  margin-top: auto;
`;

const ItemActions = styled.div`
  position: absolute;
  top: ${({ theme }) => theme.spacing[2]};
  right: ${({ theme }) => theme.spacing[2]};
  display: flex;
  gap: ${({ theme }) => theme.spacing[1]};
`;

const ActionButton = styled.button`
  width: 24px;
  height: 24px;
  border-radius: 50%;
  border: none;
  background: ${({ theme }) => theme.colors.background.tertiary};
  color: ${({ theme }) => theme.colors.text.secondary};
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 12px;
  transition: all ${({ theme }) => theme.animations.duration.fast};

  &:hover {
    background: ${({ theme }) => theme.colors.primary};
    color: white;
  }
`;

const InventoryFooter = styled.div`
  padding: ${({ theme }) => theme.spacing[4]} ${({ theme }) => theme.spacing[6]};
  border-top: 1px solid ${({ theme }) => theme.colors.border};
  background: ${({ theme }) => theme.colors.background.secondary};
  display: flex;
  justify-content: space-between;
  align-items: center;
`;

const InventoryStats = styled.div`
  display: flex;
  gap: ${({ theme }) => theme.spacing[6]};
  font-size: ${({ theme }) => theme.typography.fontSize.sm};
  color: ${({ theme }) => theme.colors.text.secondary};
`;

const StatItem = styled.div`
  display: flex;
  align-items: center;
  gap: ${({ theme }) => theme.spacing[2]};

  svg {
    color: ${({ theme }) => theme.colors.primary};
  }
`;

// Main Component
function Inventory() {
  const { state, actions } = useHelix();
  const [searchTerm, setSearchTerm] = useState('');
  const [selectedCategory, setSelectedCategory] = useState('all');
  const [inventory, setInventory] = useState([]);
  const [loading, setLoading] = useState(true);

  // Load inventory data
  const loadInventory = useCallback(async () => {
    try {
      setLoading(true);
      const inventoryData = await fiveMBridge.getInventory();
      setInventory(inventoryData || []);
    } catch (error) {
      console.error('Failed to load inventory:', error);
      setInventory([]);
    } finally {
      setLoading(false);
    }
  }, []);

  // Listen for inventory updates
  useEffect(() => {
    loadInventory();

    // Listen for FiveM messages
    const handleInventoryUpdate = (data) => {
      setInventory(data.inventory || []);
    };

    fiveMBridge.on('player:inventory:update', handleInventoryUpdate);

    return () => {
      fiveMBridge.off('player:inventory:update', handleInventoryUpdate);
    };
  }, [loadInventory]);

  // Filter items based on search and category
  const filteredItems = inventory.filter(item => {
    const matchesSearch = item.label.toLowerCase().includes(searchTerm.toLowerCase());
    const matchesCategory = selectedCategory === 'all' || item.category === selectedCategory;
    return matchesSearch && matchesCategory;
  });

  // Get unique categories
  const categories = ['all', ...new Set(inventory.map(item => item.category))];

  // Calculate inventory stats
  const totalItems = inventory.reduce((sum, item) => sum + item.amount, 0);
  const totalWeight = inventory.reduce((sum, item) => sum + (item.weight * item.amount), 0);

  // Handle item actions
  const handleUseItem = async (item) => {
    const success = await fiveMBridge.useItem(item.name);
    if (success) {
      // Refresh inventory
      loadInventory();
    }
  };

  const handleDropItem = (item) => {
    // Implement drop item logic
    console.log('Drop item:', item);
  };

  const handleGiveItem = (item) => {
    // Implement give item logic
    console.log('Give item:', item);
  };

  // Close inventory
  const handleClose = () => {
    actions.toggleInventory(false);
  };

  // Don't render if inventory is not visible
  if (!state.ui.showInventory) {
    return null;
  }

  return (
    <AnimatePresence>
      <InventoryContainer
        initial={{ opacity: 0, scale: 0.9 }}
        animate={{ opacity: 1, scale: 1 }}
        exit={{ opacity: 0, scale: 0.9 }}
        transition={{ duration: 0.2 }}
        className="helix-ui"
      >
        <InventoryHeader>
          <HeaderTitle>Inventory</HeaderTitle>
          <CloseButton onClick={handleClose}>
            <FaTimes />
          </CloseButton>
        </InventoryHeader>

        <InventoryContent>
          <InventorySidebar>
            <SearchContainer>
              <SearchInput>
                <FaSearch />
                <input
                  type="text"
                  placeholder="Search items..."
                  value={searchTerm}
                  onChange={(e) => setSearchTerm(e.target.value)}
                />
              </SearchInput>
            </SearchContainer>

            <CategoriesList>
              {categories.map(category => (
                <CategoryButton
                  key={category}
                  active={selectedCategory === category}
                  onClick={() => setSelectedCategory(category)}
                >
                  {category === 'all' ? 'All Items' : category.charAt(0).toUpperCase() + category.slice(1)}
                </CategoryButton>
              ))}
            </CategoriesList>
          </InventorySidebar>

          <InventoryMain>
            <InventoryGrid>
              {loading ? (
                <div style={{ gridColumn: '1 / -1', textAlign: 'center', padding: '2rem' }}>
                  Loading inventory...
                </div>
              ) : filteredItems.length === 0 ? (
                <div style={{ gridColumn: '1 / -1', textAlign: 'center', padding: '2rem', color: '#666' }}>
                  {searchTerm || selectedCategory !== 'all' ? 'No items found' : 'Your inventory is empty'}
                </div>
              ) : (
                filteredItems.map((item, index) => (
                  <InventoryItem
                    key={`${item.name}-${index}`}
                    initial={{ opacity: 0, y: 20 }}
                    animate={{ opacity: 1, y: 0 }}
                    transition={{ delay: index * 0.05 }}
                    whileHover={{ scale: 1.05 }}
                    whileTap={{ scale: 0.95 }}
                  >
                    <ItemIcon>
                      <FaBox />
                    </ItemIcon>
                    <ItemName>{item.label}</ItemName>
                    <ItemQuantity>x{item.amount}</ItemQuantity>

                    {item.usable && (
                      <ItemActions>
                        <ActionButton onClick={() => handleUseItem(item)} title="Use Item">
                          <FaHandPaper />
                        </ActionButton>
                      </ItemActions>
                    )}
                  </InventoryItem>
                ))
              )}
            </InventoryGrid>

            <InventoryFooter>
              <InventoryStats>
                <StatItem>
                  <FaBox />
                  {totalItems} items
                </StatItem>
                <StatItem>
                  <FaWeightHanging />
                  {totalWeight.toFixed(1)}kg
                </StatItem>
              </InventoryStats>
              <div style={{ fontSize: '0.875rem', color: '#666' }}>
                Press ESC or click outside to close
              </div>
            </InventoryFooter>
          </InventoryMain>
        </InventoryContent>
      </InventoryContainer>
    </AnimatePresence>
  );
}

export default Inventory;
