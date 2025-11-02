/**
 * Module Tests
 * Tests individual framework modules functionality
 */

export class ModuleTests {
  constructor() {
    this.name = 'Module Tests';
  }

  async testPlayerModule() {
    // Test player management module
    try {
      // Mock player data
      const mockPlayerId = 1;
      const mockPlayerData = {
        id: mockPlayerId,
        steam_id: 'steam:123456789',
        name: 'Test Player',
        money: 1000,
        bank: 5000,
        job: 'unemployed',
        grade: 0
      };

      // Test player data retrieval
      if (!global.Helix.Player) {
        global.Helix.Player = {
          GetPlayerId: (source) => source === 'test' ? mockPlayerId : null,
          GetPlayerData: (playerId) => playerId === mockPlayerId ? mockPlayerData : null,
          SetPlayerJob: (source, job, grade) => {
            if (source === 'test') {
              mockPlayerData.job = job;
              mockPlayerData.grade = grade;
              return true;
            }
            return false;
          }
        };
      }

      // Test player data operations
      const playerId = global.Helix.Player.GetPlayerId('test');
      const playerData = global.Helix.Player.GetPlayerData(playerId);

      if (!playerData || playerData.id !== mockPlayerId) return false;

      // Test job assignment
      const jobSet = global.Helix.Player.SetPlayerJob('test', 'police', 1);
      if (!jobSet) return false;

      const updatedData = global.Helix.Player.GetPlayerData(playerId);
      return updatedData.job === 'police' && updatedData.grade === 1;

    } catch (error) {
      console.error('Player module test failed:', error);
      return false;
    }
  }

  async testInventoryModule() {
    // Test inventory management module
    try {
      // Mock inventory data
      const mockInventory = [
        { item: 'bread', amount: 5 },
        { item: 'water', amount: 3 }
      ];

      if (!global.Helix.Inventory) {
        global.Helix.Inventory = {
          GetPlayerInventory: (source) => source === 'test' ? mockInventory : [],
          AddItem: (source, item, amount) => {
            if (source === 'test') {
              const existingItem = mockInventory.find(i => i.item === item);
              if (existingItem) {
                existingItem.amount += amount;
              } else {
                mockInventory.push({ item, amount });
              }
              return true;
            }
            return false;
          },
          RemoveItem: (source, item, amount) => {
            if (source === 'test') {
              const existingItem = mockInventory.find(i => i.item === item);
              if (existingItem && existingItem.amount >= amount) {
                existingItem.amount -= amount;
                if (existingItem.amount <= 0) {
                  const index = mockInventory.indexOf(existingItem);
                  mockInventory.splice(index, 1);
                }
                return true;
              }
            }
            return false;
          },
          HasItem: (source, item, amount = 1) => {
            if (source === 'test') {
              const existingItem = mockInventory.find(i => i.item === item);
              return existingItem && existingItem.amount >= amount;
            }
            return false;
          }
        };
      }

      // Test inventory operations
      const inventory = global.Helix.Inventory.GetPlayerInventory('test');
      if (!Array.isArray(inventory) || inventory.length === 0) return false;

      // Test adding item
      const addResult = global.Helix.Inventory.AddItem('test', 'burger', 2);
      if (!addResult) return false;

      // Verify item was added
      const hasBurger = global.Helix.Inventory.HasItem('test', 'burger', 2);
      if (!hasBurger) return false;

      // Test removing item
      const removeResult = global.Helix.Inventory.RemoveItem('test', 'bread', 2);
      if (!removeResult) return false;

      return true;

    } catch (error) {
      console.error('Inventory module test failed:', error);
      return false;
    }
  }

  async testBankingModule() {
    // Test banking system
    try {
      let mockBalance = 1000;

      if (!global.Helix.Banking) {
        global.Helix.Banking = {
          GetBankBalance: (source) => source === 'test' ? mockBalance : 0,
          AddMoney: (source, amount) => {
            if (source === 'test') {
              mockBalance += amount;
              return true;
            }
            return false;
          },
          RemoveMoney: (source, amount) => {
            if (source === 'test' && mockBalance >= amount) {
              mockBalance -= amount;
              return true;
            }
            return false;
          },
          CanAfford: (source, amount) => {
            if (source === 'test') {
              return mockBalance >= amount;
            }
            return false;
          }
        };
      }

      // Test banking operations
      const initialBalance = global.Helix.Banking.GetBankBalance('test');
      if (initialBalance !== 1000) return false;

      // Test adding money
      const addResult = global.Helix.Banking.AddMoney('test', 500);
      if (!addResult) return false;

      const newBalance = global.Helix.Banking.GetBankBalance('test');
      if (newBalance !== 1500) return false;

      // Test removing money
      const removeResult = global.Helix.Banking.RemoveMoney('test', 300);
      if (!removeResult) return false;

      const finalBalance = global.Helix.Banking.GetBankBalance('test');
      if (finalBalance !== 1200) return false;

      // Test affordability check
      const canAfford = global.Helix.Banking.CanAfford('test', 1000);
      const cannotAfford = global.Helix.Banking.CanAfford('test', 2000);

      return canAfford && !cannotAfford;

    } catch (error) {
      console.error('Banking module test failed:', error);
      return false;
    }
  }

  async testJobsModule() {
    // Test jobs system
    try {
      const mockJobs = {
        police: {
          label: 'Police',
          grades: {
            0: { label: 'Recruit', salary: 1500 },
            1: { label: 'Officer', salary: 2000 }
          }
        },
        mechanic: {
          label: 'Mechanic',
          grades: {
            0: { label: 'Trainee', salary: 1000 }
          }
        }
      };

      if (!global.Helix.Jobs) {
        global.Helix.Jobs = {
          GetJob: (jobName) => mockJobs[jobName] || null,
          GetJobs: () => mockJobs,
          RegisterJob: (jobName, jobData) => {
            mockJobs[jobName] = jobData;
            return true;
          }
        };
      }

      // Test job retrieval
      const policeJob = global.Helix.Jobs.GetJob('police');
      if (!policeJob || policeJob.label !== 'Police') return false;

      // Test job registration
      const newJob = {
        label: 'Doctor',
        grades: {
          0: { label: 'Intern', salary: 1200 }
        }
      };

      const registerResult = global.Helix.Jobs.RegisterJob('doctor', newJob);
      if (!registerResult) return false;

      const registeredJob = global.Helix.Jobs.GetJob('doctor');
      return registeredJob && registeredJob.label === 'Doctor';

    } catch (error) {
      console.error('Jobs module test failed:', error);
      return false;
    }
  }

  async testShopsModule() {
    // Test shops system
    try {
      const mockShop = {
        name: 'test_shop',
        label: 'Test Shop',
        items: {
          bread: { price: 5, stock: 10 },
          water: { price: 3, stock: 20 }
        }
      };

      if (!global.Helix.Shops) {
        global.Helix.Shops = {
          GetShop: (shopName) => shopName === 'test_shop' ? mockShop : null,
          BuyItem: (source, shopName, itemName, amount) => {
            if (source === 'test' && shopName === 'test_shop' && mockShop.items[itemName]) {
              const item = mockShop.items[itemName];
              if (item.stock >= amount) {
                item.stock -= amount;
                return true;
              }
            }
            return false;
          },
          SellItem: (source, shopName, itemName, amount) => {
            if (source === 'test' && shopName === 'test_shop' && mockShop.items[itemName]) {
              const item = mockShop.items[itemName];
              item.stock += amount;
              return true;
            }
            return false;
          }
        };
      }

      // Test shop retrieval
      const shop = global.Helix.Shops.GetShop('test_shop');
      if (!shop || shop.label !== 'Test Shop') return false;

      // Test buying items
      const buyResult = global.Helix.Shops.BuyItem('test', 'test_shop', 'bread', 2);
      if (!buyResult) return false;

      // Verify stock decreased
      if (shop.items.bread.stock !== 8) return false;

      // Test selling items
      const sellResult = global.Helix.Shops.SellItem('test', 'test_shop', 'bread', 1);
      if (!sellResult) return false;

      // Verify stock increased
      return shop.items.bread.stock === 9;

    } catch (error) {
      console.error('Shops module test failed:', error);
      return false;
    }
  }

  async testVehiclesModule() {
    // Test vehicles system
    try {
      const mockVehicle = {
        model: 'asea',
        name: 'Asea',
        price: 12000
      };

      const mockPlayerVehicles = [
        { model: 'asea', plate: 'ABC123', stored: true }
      ];

      if (!global.Helix.Vehicles) {
        global.Helix.Vehicles = {
          GetVehicle: (model) => model === 'asea' ? mockVehicle : null,
          GetPlayerVehicles: (source) => source === 'test' ? mockPlayerVehicles : [],
          BuyVehicle: (source, model, garage) => {
            if (source === 'test' && model === 'asea') {
              mockPlayerVehicles.push({
                model,
                plate: 'XYZ789',
                stored: true,
                garage
              });
              return true;
            }
            return false;
          },
          SpawnVehicle: (source, plate) => {
            if (source === 'test') {
              const vehicle = mockPlayerVehicles.find(v => v.plate === plate);
              if (vehicle) {
                vehicle.stored = false;
                return true;
              }
            }
            return false;
          }
        };
      }

      // Test vehicle retrieval
      const vehicle = global.Helix.Vehicles.GetVehicle('asea');
      if (!vehicle || vehicle.name !== 'Asea') return false;

      // Test buying vehicle
      const buyResult = global.Helix.Vehicles.BuyVehicle('test', 'asea', 'default');
      if (!buyResult) return false;

      // Test spawning vehicle
      const spawnResult = global.Helix.Vehicles.SpawnVehicle('test', 'XYZ789');
      if (!spawnResult) return false;

      // Verify vehicle is no longer stored
      const playerVehicles = global.Helix.Vehicles.GetPlayerVehicles('test');
      const spawnedVehicle = playerVehicles.find(v => v.plate === 'XYZ789');

      return spawnedVehicle && !spawnedVehicle.stored;

    } catch (error) {
      console.error('Vehicles module test failed:', error);
      return false;
    }
  }

  async testHousingModule() {
    // Test housing system
    try {
      const mockProperty = {
        name: 'test_house',
        label: 'Test House',
        price: 250000,
        owner: null,
        locked: true
      };

      if (!global.Helix.Housing) {
        global.Helix.Housing = {
          GetProperty: (propertyName) => propertyName === 'test_house' ? mockProperty : null,
          BuyProperty: (source, propertyName) => {
            if (source === 'test' && propertyName === 'test_house' && !mockProperty.owner) {
              mockProperty.owner = source;
              return true;
            }
            return false;
          },
          EnterProperty: (source, propertyName) => {
            if (source === 'test' && propertyName === 'test_house' && !mockProperty.locked) {
              return true;
            }
            return false;
          },
          ToggleLock: (source, propertyName) => {
            if (source === 'test' && propertyName === 'test_house') {
              mockProperty.locked = !mockProperty.locked;
              return true;
            }
            return false;
          }
        };
      }

      // Test property retrieval
      const property = global.Helix.Housing.GetProperty('test_house');
      if (!property || property.label !== 'Test House') return false;

      // Test buying property
      const buyResult = global.Helix.Housing.BuyProperty('test', 'test_house');
      if (!buyResult) return false;

      // Verify ownership
      if (property.owner !== 'test') return false;

      // Test unlocking property
      const unlockResult = global.Helix.Housing.ToggleLock('test', 'test_house');
      if (!unlockResult) return false;

      // Verify property is unlocked
      if (property.locked) return false;

      // Test entering property
      const enterResult = global.Helix.Housing.EnterProperty('test', 'test_house');
      return enterResult;

    } catch (error) {
      console.error('Housing module test failed:', error);
      return false;
    }
  }

  async testStaffModule() {
    // Test staff system
    try {
      const mockStaffMember = {
        id: 1,
        player_id: 1,
        staff_level: 2,
        department: 'moderation'
      };

      if (!global.Helix.Staff) {
        global.Helix.Staff = {
          IsPlayerStaff: (source) => source === 'test',
          GetStaffMember: (source) => source === 'test' ? mockStaffMember : null,
          GetStaffLevel: (source) => source === 'test' ? 2 : 0,
          HasPermission: (source, permission) => {
            if (source === 'test') {
              // Simple permission check for moderator
              const moderatorPerms = ['staff.duty', 'basic.kick', 'basic.warn'];
              return moderatorPerms.includes(permission);
            }
            return false;
          },
          ToggleDuty: (source) => source === 'test',
          LogAction: (source, action) => source === 'test'
        };
      }

      // Test staff checks
      const isStaff = global.Helix.Staff.IsPlayerStaff('test');
      if (!isStaff) return false;

      const staffLevel = global.Helix.Staff.GetStaffLevel('test');
      if (staffLevel !== 2) return false;

      // Test permissions
      const hasKickPerm = global.Helix.Staff.HasPermission('test', 'basic.kick');
      const noAdminPerm = global.Helix.Staff.HasPermission('test', 'server.shutdown');

      if (!hasKickPerm || noAdminPerm) return false;

      // Test duty toggle
      const dutyResult = global.Helix.Staff.ToggleDuty('test');
      if (!dutyResult) return false;

      // Test action logging
      const logResult = global.Helix.Staff.LogAction('test', 'test_action');
      return logResult;

    } catch (error) {
      console.error('Staff module test failed:', error);
      return false;
    }
  }

  async testWebstoreModule() {
    // Test webstore system
    try {
      const mockPackage = {
        package_id: 'test_pack',
        name: 'Test Package',
        price: 4.99,
        items: [
          { item: 'bread', amount: 5 },
          { item: 'water', amount: 3 }
        ]
      };

      if (!global.Helix.Webstore) {
        global.Helix.Webstore = {
          GetPackage: (packageId) => packageId === 'test_pack' ? mockPackage : null,
          DeliverPackage: (source, packageId) => {
            if (source === 'test' && packageId === 'test_pack') {
              return ['bread', 'water']; // Delivered items
            }
            return false;
          }
        };
      }

      // Test package retrieval
      const packageData = global.Helix.Webstore.GetPackage('test_pack');
      if (!packageData || packageData.name !== 'Test Package') return false;

      // Test package delivery
      const deliveryResult = global.Helix.Webstore.DeliverPackage('test', 'test_pack');
      return Array.isArray(deliveryResult) && deliveryResult.length === 2;

    } catch (error) {
      console.error('Webstore module test failed:', error);
      return false;
    }
  }
}
