/**
 * Helix-Core Test Suite
 * Comprehensive testing framework for validating all components
 */

import { TestRunner } from './TestRunner.js';
import { FrameworkTests } from './tests/FrameworkTests.js';
import { DatabaseTests } from './tests/DatabaseTests.js';
import { ModuleTests } from './tests/ModuleTests.js';
import { NUITests } from './tests/NUITests.js';
import { ReactTests } from './tests/ReactTests.js';

class HelixTestSuite {
  constructor() {
    this.runner = new TestRunner();
    this.results = {
      passed: 0,
      failed: 0,
      skipped: 0,
      total: 0,
      duration: 0
    };
  }

  async runAllTests() {
    console.log('🚀 Starting Helix-Core Test Suite...\n');

    const startTime = Date.now();

    try {
      // Initialize framework for testing
      await this.initializeFramework();

      // Run test suites
      const testSuites = [
        new FrameworkTests(),
        new DatabaseTests(),
        new ModuleTests(),
        new NUITests(),
        new ReactTests()
      ];

      for (const testSuite of testSuites) {
        console.log(`\n📋 Running ${testSuite.name}...`);
        await this.runner.runSuite(testSuite);
      }

      // Generate final report
      this.generateReport();

    } catch (error) {
      console.error('❌ Test suite failed:', error);
      process.exit(1);
    }

    const endTime = Date.now();
    this.results.duration = endTime - startTime;

    console.log(`\n⏱️  Total execution time: ${this.results.duration}ms`);
    console.log(`✅ Tests passed: ${this.results.passed}`);
    console.log(`❌ Tests failed: ${this.results.failed}`);
    console.log(`⏭️  Tests skipped: ${this.results.skipped}`);

    const exitCode = this.results.failed > 0 ? 1 : 0;
    process.exit(exitCode);
  }

  async initializeFramework() {
    console.log('🔧 Initializing framework for testing...');

    // Mock FiveM environment
    global.GetConvar = (key, defaultValue) => {
      const mockConfig = {
        'sv_maxclients': '64',
        'gametype': 'gta5',
        'mapname': 'gta5'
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
    if (typeof global.MySQL === 'undefined') {
      global.MySQL = {
        Async: {
          execute: async () => true,
          fetchAll: async () => [],
          fetchScalar: async () => null
        },
        Sync: {
          fetchAll: () => [],
          fetchScalar: () => null
        },
        ready: (callback) => setTimeout(callback, 100)
      };
    }

    console.log('✅ Framework initialized for testing');
  }

  generateReport() {
    console.log('\n📊 Test Results Summary');
    console.log('='.repeat(50));

    const { passed, failed, total } = this.results;
    const successRate = total > 0 ? ((passed / total) * 100).toFixed(1) : 0;

    console.log(`Total Tests: ${total}`);
    console.log(`Passed: ${passed}`);
    console.log(`Failed: ${failed}`);
    console.log(`Success Rate: ${successRate}%`);

    if (failed === 0) {
      console.log('\n🎉 All tests passed! Framework is ready for production.');
    } else {
      console.log(`\n⚠️  ${failed} test(s) failed. Please review the errors above.`);
    }
  }

  // Update results from test runner
  updateResults(results) {
    this.results.passed += results.passed;
    this.results.failed += results.failed;
    this.results.skipped += results.skipped;
    this.results.total += results.total;
  }
}


// Export for use in tests
export { HelixTestSuite };

// Run tests if this file is executed directly
if (typeof window === 'undefined' && import.meta.url === `file://${process.argv[1]}`) {
  const testSuite = new HelixTestSuite();
  global.testSuite = testSuite;
  testSuite.runAllTests().catch(console.error);
}
