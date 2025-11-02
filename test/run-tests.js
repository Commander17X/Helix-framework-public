#!/usr/bin/env node

/**
 * Helix-Core Test Runner
 * Command-line tool to run the comprehensive test suite
 */

import { HelixTestSuite } from './index.js';
import { TestRunner } from './TestRunner.js';

class TestCLI {
  constructor() {
    this.args = process.argv.slice(2);
    this.options = this.parseArgs();
  }

  parseArgs() {
    const options = {
      verbose: false,
      bail: false,
      grep: null,
      timeout: 30000,
      reporter: 'spec'
    };

    for (let i = 0; i < this.args.length; i++) {
      const arg = this.args[i];

      switch (arg) {
        case '--verbose':
        case '-v':
          options.verbose = true;
          break;
        case '--bail':
        case '-b':
          options.bail = true;
          break;
        case '--grep':
        case '-g':
          options.grep = this.args[++i];
          break;
        case '--timeout':
        case '-t':
          options.timeout = parseInt(this.args[++i]);
          break;
        case '--reporter':
        case '-r':
          options.reporter = this.args[++i];
          break;
        case '--help':
        case '-h':
          this.showHelp();
          process.exit(0);
          break;
      }
    }

    return options;
  }

  showHelp() {
    console.log(`
Helix-Core Test Runner

Usage: node test/run-tests.js [options]

Options:
  -v, --verbose          Show detailed test output
  -b, --bail             Stop on first test failure
  -g, --grep <pattern>   Run only tests matching pattern
  -t, --timeout <ms>     Set test timeout (default: 30000ms)
  -r, --reporter <type>  Test reporter (spec, dot, json)
  -h, --help             Show this help message

Examples:
  node test/run-tests.js                    # Run all tests
  node test/run-tests.js --verbose          # Run with verbose output
  node test/run-tests.js --grep "database"  # Run only database tests
  node test/run-tests.js --bail             # Stop on first failure

Test Suites:
  Framework Tests        - Core framework functionality
  Database Tests         - MySQL connection and queries
  Module Tests          - Individual module functionality
  NUI Tests             - User interface components
  React Tests           - React build system and components
`);
  }

  async run() {
    console.log('🚀 Helix-Core Test Runner');
    console.log('========================\n');

    if (this.options.verbose) {
      console.log('Options:', this.options);
      console.log('');
    }

    // Set global test timeout
    const originalTimeout = global.setTimeout;
    global.setTimeout = (fn, delay) => {
      if (delay > this.options.timeout) {
        console.warn(`Warning: Test timeout ${delay}ms exceeds configured timeout ${this.options.timeout}ms`);
      }
      return originalTimeout(fn, Math.min(delay, this.options.timeout));
    };

    try {
      const testSuite = new HelixTestSuite();

      // Override test suite to support options
      if (this.options.grep) {
        testSuite.runAllTests = async () => {
          console.log(`Running tests matching: ${this.options.grep}\n`);

          // Filter tests by grep pattern
          // This is a simplified implementation
          await this.runFilteredTests(testSuite, this.options.grep);
        };
      }

      if (this.options.bail) {
        // Set up bail-on-fail behavior
        this.setupBailOnFail(testSuite);
      }

      await testSuite.runAllTests();

    } catch (error) {
      console.error('❌ Test runner failed:', error);
      process.exit(1);
    }
  }

  async runFilteredTests(testSuite, pattern) {
    const { FrameworkTests, DatabaseTests, ModuleTests, NUITests, ReactTests } = await import('./tests/index.js');

    const testSuites = [
      new FrameworkTests(),
      new DatabaseTests(),
      new ModuleTests(),
      new NUITests(),
      new ReactTests()
    ];

    let totalPassed = 0;
    let totalFailed = 0;
    let totalSkipped = 0;

    for (const suite of testSuites) {
      console.log(`\n📋 Running ${suite.name}...`);

      const suiteResults = {
        passed: 0,
        failed: 0,
        skipped: 0,
        total: 0
      };

      for (const testName of Object.getOwnPropertyNames(Object.getPrototypeOf(suite))) {
        if (testName.startsWith('test') && typeof suite[testName] === 'function') {
          // Check if test name matches pattern
          if (pattern && !testName.toLowerCase().includes(pattern.toLowerCase())) {
            continue;
          }

          suiteResults.total++;

          try {
            const result = await suite[testName]();

            if (result === 'skipped') {
              suiteResults.skipped++;
              console.log(`  ⏭️  ${testName} - SKIPPED`);
            } else if (result) {
              suiteResults.passed++;
              console.log(`  ✅ ${testName} - PASSED`);
            } else {
              suiteResults.failed++;
              console.log(`  ❌ ${testName} - FAILED`);
            }
          } catch (error) {
            suiteResults.failed++;
            console.log(`  ❌ ${testName} - FAILED: ${error.message}`);
          }
        }
      }

      console.log(`\n📈 ${suite.name} Results: ${suiteResults.passed}/${suiteResults.total} passed`);

      totalPassed += suiteResults.passed;
      totalFailed += suiteResults.failed;
      totalSkipped += suiteResults.skipped;
    }

    console.log('\n📊 Filtered Test Results Summary');
    console.log('='.repeat(40));
    console.log(`Passed: ${totalPassed}`);
    console.log(`Failed: ${totalFailed}`);
    console.log(`Skipped: ${totalSkipped}`);
  }

  setupBailOnFail(testSuite) {
    // Override test methods to bail on first failure
    const originalRunSuite = TestRunner.prototype.runSuite;

    TestRunner.prototype.runSuite = async function(testSuite) {
      const suiteResults = {
        passed: 0,
        failed: 0,
        skipped: 0,
        total: 0
      };

      for (const testName of Object.getOwnPropertyNames(Object.getPrototypeOf(testSuite))) {
        if (testName.startsWith('test') && typeof testSuite[testName] === 'function') {
          suiteResults.total++;

          try {
            const result = await testSuite[testName]();

            if (result === 'skipped') {
              suiteResults.skipped++;
              console.log(`  ⏭️  ${testName} - SKIPPED`);
            } else if (result) {
              suiteResults.passed++;
              console.log(`  ✅ ${testName} - PASSED`);
            } else {
              suiteResults.failed++;
              console.log(`  ❌ ${testName} - FAILED`);
              throw new Error('Bailing on first failure');
            }
          } catch (error) {
            suiteResults.failed++;
            console.log(`  ❌ ${testName} - FAILED: ${error.message}`);
            if (error.message !== 'Bailing on first failure') {
              throw error; // Re-throw actual errors
            }
            throw error; // Bail on first failure
          }
        }
      }

      return suiteResults;
    };
  }
}

// Run CLI if this file is executed directly
if (typeof window === 'undefined' && import.meta.url === `file://${process.argv[1]}`) {
  const cli = new TestCLI();
  cli.run().catch(console.error);
}

export { TestCLI };
