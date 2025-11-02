// FiveM Bridge - Communication between React and FiveM
export class FiveMBridge {
  constructor() {
    this.isFiveM = this.checkIfFiveM();
    this.callbacks = new Map();
    this.eventListeners = new Map();
  }

  // Check if running in FiveM environment
  checkIfFiveM() {
    return typeof window !== 'undefined' &&
           window.GetParentResourceName &&
           window.SendNUIMessage &&
           window.RegisterNuiCallback;
  }

  // Initialize the bridge
  init() {
    if (!this.isFiveM) {
      console.warn('FiveM Bridge: Not running in FiveM environment');
      return;
    }

    console.log('FiveM Bridge: Initialized');

    // Register global NUI callbacks
    this.registerCallbacks();
  }

  // Register NUI callbacks
  registerCallbacks() {
    // Register callback for sending data back to client
    window.RegisterNuiCallback('sendData', (data, cb) => {
      this.handleCallback(data, cb);
    });

    // Register callback for triggering events
    window.RegisterNuiCallback('triggerEvent', (data, cb) => {
      this.handleEvent(data);
      cb({ success: true });
    });
  }

  // Handle incoming messages from client
  handleMessage(data) {
    if (!data || !data.type) return;

    // Emit event to React components
    this.emit(data.type, data);

    // Handle specific message types
    switch (data.type) {
      case 'showInventory':
        this.emit('ui:inventory:show', data);
        break;
      case 'hideInventory':
        this.emit('ui:inventory:hide', data);
        break;
      case 'showNotification':
        this.emit('ui:notification:show', data);
        break;
      case 'showRadialMenu':
        this.emit('ui:radialmenu:show', data);
        break;
      case 'hideRadialMenu':
        this.emit('ui:radialmenu:hide', data);
      case 'showProgress':
        this.emit('ui:progress:show', data);
        break;
      case 'updateProgress':
        this.emit('ui:progress:update', data);
        break;
      case 'hideProgress':
        this.emit('ui:progress:hide', data);
        break;
      case 'showTextUI':
        this.emit('ui:textui:show', data);
        break;
      case 'hideTextUI':
        this.emit('ui:textui:hide', data);
        break;
      case 'showContextMenu':
        this.emit('ui:contextmenu:show', data);
        break;
      case 'hideContextMenu':
        this.emit('ui:contextmenu:hide', data);
        break;
      case 'showSkillCheck':
        this.emit('ui:skillcheck:show', data);
        break;
      case 'showActionPanel':
        this.emit('ui:actionpanel:show', data);
        break;
      case 'showNPCDialog':
        this.emit('ui:npcdialog:show', data);
        break;
      case 'updatePlayerData':
        this.emit('player:data:update', data);
        break;
      case 'updateInventory':
        this.emit('player:inventory:update', data);
        break;
      case 'updateShops':
        this.emit('game:shops:update', data);
        break;
      case 'updateVehicles':
        this.emit('game:vehicles:update', data);
        break;
      case 'updateProperties':
        this.emit('game:properties:update', data);
        break;
      case 'updateStaff':
        this.emit('game:staff:update', data);
        break;
      default:
        // Custom event handling
        this.emit(`custom:${data.type}`, data);
        break;
    }
  }

  // Send data to client
  sendData(type, data = {}) {
    if (!this.isFiveM) {
      console.log('FiveM Bridge: Mock sendData', { type, data });
      return;
    }

    const message = {
      type,
      ...data,
      timestamp: Date.now()
    };

    window.SendNUIMessage(JSON.stringify(message));
  }

  // Send callback response
  handleCallback(data, callback) {
    if (callback) {
      callback(data);
    }
  }

  // Handle events
  handleEvent(data) {
    this.emit(data.event, data.data || {});
  }

  // Event system for React components
  on(event, callback) {
    if (!this.eventListeners.has(event)) {
      this.eventListeners.set(event, []);
    }
    this.eventListeners.get(event).push(callback);
  }

  off(event, callback) {
    if (this.eventListeners.has(event)) {
      const listeners = this.eventListeners.get(event);
      const index = listeners.indexOf(callback);
      if (index > -1) {
        listeners.splice(index, 1);
      }
    }
  }

  emit(event, data) {
    if (this.eventListeners.has(event)) {
      this.eventListeners.get(event).forEach(callback => {
        try {
          callback(data);
        } catch (error) {
          console.error(`FiveM Bridge: Error in event callback for ${event}:`, error);
        }
      });
    }
  }

  // Utility methods for common operations
  showNotification(notificationData) {
    this.sendData('showNotification', notificationData);
  }

  showProgress(progressData) {
    this.sendData('showProgress', progressData);
  }

  hideProgress() {
    this.sendData('hideProgress');
  }

  showRadialMenu(menuData) {
    this.sendData('showRadialMenu', menuData);
  }

  hideRadialMenu() {
    this.sendData('hideRadialMenu');
  }

  showTextUI(textUIData) {
    this.sendData('showTextUI', textUIData);
  }

  hideTextUI(id) {
    this.sendData('hideTextUI', { id });
  }

  // Get parent resource name
  getParentResourceName() {
    if (this.isFiveM) {
      return window.GetParentResourceName();
    }
    return 'helix-core';
  }

  // Register NUI callback
  registerNUICallback(name, callback) {
    if (this.isFiveM) {
      window.RegisterNuiCallback(name, callback);
    } else {
      console.log(`FiveM Bridge: Mock register NUI callback: ${name}`);
    }
  }

  // Fetch data from server
  async fetchServer(endpoint, data = {}) {
    return new Promise((resolve, reject) => {
      if (!this.isFiveM) {
        // Mock response for development
        setTimeout(() => {
          resolve({ success: true, data: { mock: true } });
        }, 100);
        return;
      }

      this.registerNUICallback(`fetch_${endpoint}_${Date.now()}`, (response) => {
        if (response.success) {
          resolve(response);
        } else {
          reject(response);
        }
      });

      this.sendData('fetchServer', { endpoint, data });
    });
  }

  // Get player data
  async getPlayerData() {
    try {
      const response = await this.fetchServer('getPlayerData');
      return response.data;
    } catch (error) {
      console.error('FiveM Bridge: Failed to get player data:', error);
      return null;
    }
  }

  // Get inventory
  async getInventory() {
    try {
      const response = await this.fetchServer('getInventory');
      return response.data;
    } catch (error) {
      console.error('FiveM Bridge: Failed to get inventory:', error);
      return [];
    }
  }

  // Use item
  async useItem(itemName, amount = 1) {
    try {
      const response = await this.fetchServer('useItem', { itemName, amount });
      return response.success;
    } catch (error) {
      console.error('FiveM Bridge: Failed to use item:', error);
      return false;
    }
  }

  // Get shops
  async getShops() {
    try {
      const response = await this.fetchServer('getShops');
      return response.data;
    } catch (error) {
      console.error('FiveM Bridge: Failed to get shops:', error);
      return [];
    }
  }

  // Get vehicles
  async getVehicles() {
    try {
      const response = await this.fetchServer('getVehicles');
      return response.data;
    } catch (error) {
      console.error('FiveM Bridge: Failed to get vehicles:', error);
      return [];
    }
  }

  // Get properties
  async getProperties() {
    try {
      const response = await this.fetchServer('getProperties');
      return response.data;
    } catch (error) {
      console.error('FiveM Bridge: Failed to get properties:', error);
      return [];
    }
  }

  // Get staff data
  async getStaff() {
    try {
      const response = await this.fetchServer('getStaff');
      return response.data;
    } catch (error) {
      console.error('FiveM Bridge: Failed to get staff:', error);
      return [];
    }
  }

  // Purchase item
  async purchaseItem(shopId, itemName, amount = 1) {
    try {
      const response = await this.fetchServer('purchaseItem', { shopId, itemName, amount });
      return response.success;
    } catch (error) {
      console.error('FiveM Bridge: Failed to purchase item:', error);
      return false;
    }
  }

  // Sell item
  async sellItem(shopId, itemName, amount = 1) {
    try {
      const response = await this.fetchServer('sellItem', { shopId, itemName, amount });
      return response.success;
    } catch (error) {
      console.error('FiveM Bridge: Failed to sell item:', error);
      return false;
    }
  }

  // Spawn vehicle
  async spawnVehicle(plate) {
    try {
      const response = await this.fetchServer('spawnVehicle', { plate });
      return response.success;
    } catch (error) {
      console.error('FiveM Bridge: Failed to spawn vehicle:', error);
      return false;
    }
  }

  // Store vehicle
  async storeVehicle(plate) {
    try {
      const response = await this.fetchServer('storeVehicle', { plate });
      return response.success;
    } catch (error) {
      console.error('FiveM Bridge: Failed to store vehicle:', error);
      return false;
    }
  }

  // Enter property
  async enterProperty(propertyId) {
    try {
      const response = await this.fetchServer('enterProperty', { propertyId });
      return response.success;
    } catch (error) {
      console.error('FiveM Bridge: Failed to enter property:', error);
      return false;
    }
  }

  // Staff actions
  async toggleStaffDuty() {
    try {
      const response = await this.fetchServer('toggleStaffDuty');
      return response.success;
    } catch (error) {
      console.error('FiveM Bridge: Failed to toggle staff duty:', error);
      return false;
    }
  }

  // Log staff action
  async logStaffAction(action, details) {
    try {
      const response = await this.fetchServer('logStaffAction', { action, details });
      return response.success;
    } catch (error) {
      console.error('FiveM Bridge: Failed to log staff action:', error);
      return false;
    }
  }
}

// Create singleton instance
export const fiveMBridge = new FiveMBridge();

// Export default
export default fiveMBridge;
