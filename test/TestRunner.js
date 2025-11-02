/**
 * TestRunner - Utility class for running test suites
 */
export class TestRunner {
  constructor() {
    this.results = {
      passed: 0,
      failed: 0,
      skipped: 0,
      total: 0
    };
    this.startTime = null;
    this.endTime = null;
  }

  async runSuite(testSuite) {
    console.log(`\n🧪 Running ${testSuite.name || 'Test Suite'}...`);

    this.startTime = Date.now();
    const suiteResults = {
      passed: 0,
      failed: 0,
      skipped: 0,
      total: 0
    };

    // Get all test methods
    const testMethods = Object.getOwnPropertyNames(Object.getPrototypeOf(testSuite))
      .filter(method => method.startsWith('test') && typeof testSuite[method] === 'function');

    suiteResults.total = testMethods.length;

    for (const testName of testMethods) {
      try {
        console.log(`  ↳ Running ${testName}...`);

        const result = await testSuite[testName]();

        if (result === 'skipped') {
          suiteResults.skipped++;
          console.log(`  ⏭️  ${testName} - SKIPPED`);
        } else if (result === true || result === undefined) {
          suiteResults.passed++;
          console.log(`  ✅ ${testName} - PASSED`);
        } else {
          suiteResults.failed++;
          console.log(`  ❌ ${testName} - FAILED`);
        }
      } catch (error) {
        suiteResults.failed++;
        console.log(`  ❌ ${testName} - FAILED: ${error.message}`);
        console.error(`     ${error.stack}`);
      }
    }

    this.endTime = Date.now();
    const duration = this.endTime - this.startTime;

    console.log(`\n📊 ${testSuite.name || 'Test Suite'} completed in ${duration}ms`);
    console.log(`   ✅ Passed: ${suiteResults.passed}`);
    console.log(`   ❌ Failed: ${suiteResults.failed}`);
    console.log(`   ⏭️  Skipped: ${suiteResults.skipped}`);

    // Update global results
    Object.assign(this.results, suiteResults);

    return suiteResults;
  }

  async runTest(testFunction, testName = 'Anonymous Test') {
    try {
      const startTime = Date.now();
      const result = await testFunction();
      const endTime = Date.now();
      const duration = endTime - startTime;

      if (result === 'skipped') {
        console.log(`⏭️  ${testName} - SKIPPED (${duration}ms)`);
        this.results.skipped++;
      } else if (result === true || result === undefined) {
        console.log(`✅ ${testName} - PASSED (${duration}ms)`);
        this.results.passed++;
      } else {
        console.log(`❌ ${testName} - FAILED (${duration}ms)`);
        this.results.failed++;
      }

      this.results.total++;
      return result;
    } catch (error) {
      console.log(`❌ ${testName} - ERROR: ${error.message}`);
      this.results.failed++;
      this.results.total++;
      throw error;
    }
  }

  // Assertion helpers
  assert(condition, message = 'Assertion failed') {
    if (!condition) {
      throw new Error(message);
    }
    return true;
  }

  assertEqual(actual, expected, message = '') {
    const fullMessage = message ? `${message}: ` : '';
    if (actual !== expected) {
      throw new Error(`${fullMessage}Expected ${JSON.stringify(expected)}, got ${JSON.stringify(actual)}`);
    }
    return true;
  }

  assertDeepEqual(actual, expected, message = '') {
    const fullMessage = message ? `${message}: ` : '';
    const actualStr = JSON.stringify(actual);
    const expectedStr = JSON.stringify(expected);

    if (actualStr !== expectedStr) {
      throw new Error(`${fullMessage}Expected ${expectedStr}, got ${actualStr}`);
    }
    return true;
  }

  assertThrows(fn, expectedError = null, message = 'Expected function to throw') {
    try {
      const result = fn();
      if (result && typeof result.then === 'function') {
        // Handle promises
        return result.then(() => {
          throw new Error(message);
        }).catch((error) => {
          if (expectedError && error.message !== expectedError) {
            throw new Error(`Expected error "${expectedError}", got "${error.message}"`);
          }
          return true;
        });
      } else {
        throw new Error(message);
      }
    } catch (error) {
      if (expectedError && error.message !== expectedError) {
        throw new Error(`Expected error "${expectedError}", got "${error.message}"`);
      }
      return true;
    }
  }

  assertType(value, expectedType, message = '') {
    const fullMessage = message ? `${message}: ` : '';
    if (typeof value !== expectedType) {
      throw new Error(`${fullMessage}Expected type ${expectedType}, got ${typeof value}`);
    }
    return true;
  }

  assertInstanceOf(value, expectedClass, message = '') {
    const fullMessage = message ? `${message}: ` : '';
    if (!(value instanceof expectedClass)) {
      throw new Error(`${fullMessage}Expected instance of ${expectedClass.name}`);
    }
    return true;
  }

  // Mock utilities for testing
  mockFunction(originalFn = () => {}, name = 'mockFunction') {
    const mock = {
      name,
      calls: [],
      returns: [],
      implementations: [],

      reset() {
        mock.calls = [];
        mock.returns = [];
        mock.implementations = [];
      },

      get lastCall() {
        return mock.calls[mock.calls.length - 1];
      },

      get callCount() {
        return mock.calls.length;
      }
    };

    const mockFn = function(...args) {
      mock.calls.push(args);

      // Find implementation for these args
      for (const impl of mock.implementations) {
        if (impl.matcher && impl.matcher(args)) {
          const result = impl.fn(...args);
          mock.returns.push(result);
          return result;
        }
      }

      // Default implementation
      const result = originalFn(...args);
      mock.returns.push(result);
      return result;
    };

    mockFn.mock = mock;
    mockFn.mockReturnValue = (value) => {
      mock.implementations.push({
        matcher: null,
        fn: () => value
      });
      return mockFn;
    };

    mockFn.mockImplementation = (fn) => {
      mock.implementations.push({
        matcher: null,
        fn
      });
      return mockFn;
    };

    mockFn.mockReturnValueOnce = (value) => {
      mock.implementations.unshift({
        matcher: null,
        fn: () => value,
        once: true
      });
      return mockFn;
    };

    return mockFn;
  }

  // Performance testing
  async measurePerformance(fn, iterations = 1000) {
    const times = [];

    for (let i = 0; i < iterations; i++) {
      const start = performance.now();
      await fn();
      const end = performance.now();
      times.push(end - start);
    }

    const avg = times.reduce((a, b) => a + b, 0) / times.length;
    const min = Math.min(...times);
    const max = Math.max(...times);

    return { avg, min, max, iterations };
  }

  // Memory leak detection (basic)
  async detectMemoryLeaks(testFn, iterations = 100) {
    const initialMemory = performance.memory ? performance.memory.usedJSHeapSize : 0;

    for (let i = 0; i < iterations; i++) {
      await testFn();
    }

    const finalMemory = performance.memory ? performance.memory.usedJSHeapSize : 0;
    const memoryIncrease = finalMemory - initialMemory;

    return {
      initialMemory,
      finalMemory,
      memoryIncrease,
      hasLeak: memoryIncrease > 1024 * 1024 // 1MB threshold
    };
  }
}
