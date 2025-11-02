#!/usr/bin/env node

/**
 * Test Report Generator
 * Generates comprehensive test reports and validation summaries
 */

const fs = require('fs');
const path = require('path');

class TestReportGenerator {
  constructor() {
    this.reportsDir = path.join(__dirname, 'reports');
    this.ensureReportsDir();
  }

  ensureReportsDir() {
    if (!fs.existsSync(this.reportsDir)) {
      fs.mkdirSync(this.reportsDir, { recursive: true });
    }
  }

  generateReport(testResults, options = {}) {
    const timestamp = new Date().toISOString().replace(/[:.]/g, '-');
    const reportName = `test-report-${timestamp}.json`;
    const reportPath = path.join(this.reportsDir, reportName);

    const report = {
      metadata: {
        generatedAt: new Date().toISOString(),
        frameworkVersion: this.getFrameworkVersion(),
        nodeVersion: process.version,
        platform: process.platform,
        testEnvironment: options.environment || 'development'
      },
      summary: {
        totalTests: testResults.total || 0,
        passedTests: testResults.passed || 0,
        failedTests: testResults.failed || 0,
        skippedTests: testResults.skipped || 0,
        successRate: testResults.total > 0 ?
          ((testResults.passed / testResults.total) * 100).toFixed(1) + '%' : '0%',
        duration: testResults.duration || 0
      },
      results: testResults.details || {},
      recommendations: this.generateRecommendations(testResults),
      systemInfo: this.getSystemInfo()
    };

    // Write JSON report
    fs.writeFileSync(reportPath, JSON.stringify(report, null, 2));

    // Generate HTML report
    const htmlReport = this.generateHTMLReport(report);
    const htmlPath = path.join(this.reportsDir, `test-report-${timestamp}.html`);
    fs.writeFileSync(htmlPath, htmlReport);

    // Generate summary for console
    this.printConsoleSummary(report);

    console.log(`\n📄 Detailed reports saved:`);
    console.log(`   JSON: ${reportPath}`);
    console.log(`   HTML: ${htmlPath}`);

    return report;
  }

  getFrameworkVersion() {
    try {
      const packagePath = path.join(__dirname, '..', 'fxmanifest.lua');
      const content = fs.readFileSync(packagePath, 'utf8');
      const versionMatch = content.match(/version '([^']+)'/);
      return versionMatch ? versionMatch[1] : 'Unknown';
    } catch {
      return 'Unknown';
    }
  }

  getSystemInfo() {
    return {
      platform: process.platform,
      arch: process.arch,
      nodeVersion: process.version,
      totalMemory: process.memoryUsage().heapTotal,
      usedMemory: process.memoryUsage().heapUsed,
      uptime: process.uptime(),
      cwd: process.cwd()
    };
  }

  generateRecommendations(testResults) {
    const recommendations = [];

    const successRate = testResults.total > 0 ?
      (testResults.passed / testResults.total) * 100 : 0;

    if (successRate < 80) {
      recommendations.push({
        priority: 'critical',
        message: 'Test success rate is below 80%. Critical issues need attention.',
        action: 'Review failed tests and fix core functionality.'
      });
    } else if (successRate < 90) {
      recommendations.push({
        priority: 'high',
        message: 'Test success rate is below 90%. Some issues need resolution.',
        action: 'Address failed tests before production deployment.'
      });
    }

    if (testResults.failed > 0) {
      recommendations.push({
        priority: 'medium',
        message: `${testResults.failed} tests failed. Review error messages for details.`,
        action: 'Check test output and fix identified issues.'
      });
    }

    if (testResults.duration > 300000) { // 5 minutes
      recommendations.push({
        priority: 'low',
        message: 'Test suite took longer than 5 minutes to complete.',
        action: 'Consider optimizing test performance or parallelizing tests.'
      });
    }

    // Framework-specific recommendations
    if (!testResults.databaseConnected && testResults.databaseEnabled) {
      recommendations.push({
        priority: 'high',
        message: 'Database tests failed. Database connectivity issues detected.',
        action: 'Verify MySQL configuration and connection settings.'
      });
    }

    if (testResults.reactBuildFailed) {
      recommendations.push({
        priority: 'medium',
        message: 'React build system has issues.',
        action: 'Check webpack configuration and React dependencies.'
      });
    }

    return recommendations;
  }

  generateHTMLReport(report) {
    const statusColor = report.summary.failedTests > 0 ? '#ff4444' :
                       report.summary.passedTests === report.summary.totalTests ? '#00ff88' : '#ffaa00';

    return `
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Helix-Core Test Report</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: #0a0a0a;
            color: #ffffff;
            line-height: 1.6;
        }

        .container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
        }

        .header {
            background: linear-gradient(135deg, #00ffc8 0%, #00d4a8 100%);
            color: #000;
            padding: 30px;
            border-radius: 12px;
            margin-bottom: 30px;
            text-align: center;
        }

        .summary {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }

        .summary-card {
            background: rgba(255, 255, 255, 0.05);
            border: 1px solid rgba(255, 255, 255, 0.1);
            border-radius: 8px;
            padding: 20px;
            text-align: center;
        }

        .summary-card h3 {
            color: #00ffc8;
            margin-bottom: 10px;
            font-size: 2rem;
        }

        .summary-card p {
            color: #cccccc;
            font-size: 0.9rem;
        }

        .status {
            color: ${statusColor};
            font-weight: bold;
            font-size: 1.2rem;
        }

        .recommendations {
            background: rgba(255, 107, 107, 0.1);
            border: 1px solid #ff6b6b;
            border-radius: 8px;
            padding: 20px;
            margin-bottom: 30px;
        }

        .recommendations h3 {
            color: #ff6b6b;
            margin-bottom: 15px;
        }

        .recommendation {
            background: rgba(255, 255, 255, 0.05);
            border-radius: 6px;
            padding: 15px;
            margin-bottom: 10px;
        }

        .recommendation.high { border-left: 4px solid #ffaa00; }
        .recommendation.critical { border-left: 4px solid #ff4444; }
        .recommendation.medium { border-left: 4px solid #4488ff; }
        .recommendation.low { border-left: 4px solid #00ff88; }

        .system-info {
            background: rgba(255, 255, 255, 0.05);
            border-radius: 8px;
            padding: 20px;
        }

        .system-info h3 {
            color: #00ffc8;
            margin-bottom: 15px;
        }

        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 15px;
        }

        .info-item {
            display: flex;
            justify-content: space-between;
            padding: 8px 0;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }

        .info-item:last-child {
            border-bottom: none;
        }

        .footer {
            text-align: center;
            margin-top: 40px;
            color: #666;
            font-size: 0.9rem;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>Helix-Core Test Report</h1>
            <p>Generated on ${new Date(report.metadata.generatedAt).toLocaleString()}</p>
            <div class="status">
                ${report.summary.failedTests > 0 ? '❌ Tests Failed' :
                  report.summary.passedTests === report.summary.totalTests ? '✅ All Tests Passed' :
                  '⚠️ Some Tests Failed'}
            </div>
        </div>

        <div class="summary">
            <div class="summary-card">
                <h3>${report.summary.totalTests}</h3>
                <p>Total Tests</p>
            </div>
            <div class="summary-card">
                <h3 style="color: #00ff88;">${report.summary.passedTests}</h3>
                <p>Passed</p>
            </div>
            <div class="summary-card">
                <h3 style="color: #ff4444;">${report.summary.failedTests}</h3>
                <p>Failed</p>
            </div>
            <div class="summary-card">
                <h3 style="color: #ffaa00;">${report.summary.successRate}</h3>
                <p>Success Rate</p>
            </div>
            <div class="summary-card">
                <h3 style="color: #4488ff;">${(report.summary.duration / 1000).toFixed(1)}s</h3>
                <p>Duration</p>
            </div>
        </div>

        ${report.recommendations.length > 0 ? `
        <div class="recommendations">
            <h3>📋 Recommendations</h3>
            ${report.recommendations.map(rec => `
                <div class="recommendation ${rec.priority}">
                    <strong>${rec.priority.toUpperCase()}:</strong> ${rec.message}
                    <br><em>💡 ${rec.action}</em>
                </div>
            `).join('')}
        </div>
        ` : ''}

        <div class="system-info">
            <h3>🖥️ System Information</h3>
            <div class="info-grid">
                <div>
                    <div class="info-item">
                        <span>Framework Version:</span>
                        <span>${report.metadata.frameworkVersion}</span>
                    </div>
                    <div class="info-item">
                        <span>Node Version:</span>
                        <span>${report.metadata.nodeVersion}</span>
                    </div>
                    <div class="info-item">
                        <span>Platform:</span>
                        <span>${report.systemInfo.platform}</span>
                    </div>
                </div>
                <div>
                    <div class="info-item">
                        <span>Architecture:</span>
                        <span>${report.systemInfo.arch}</span>
                    </div>
                    <div class="info-item">
                        <span>Total Memory:</span>
                        <span>${(report.systemInfo.totalMemory / 1024 / 1024).toFixed(1)} MB</span>
                    </div>
                    <div class="info-item">
                        <span>Used Memory:</span>
                        <span>${(report.systemInfo.usedMemory / 1024 / 1024).toFixed(1)} MB</span>
                    </div>
                </div>
            </div>
        </div>

        <div class="footer">
            <p>Helix-Core Test Report - Generated by Helix Test Suite</p>
            <p>For support and documentation, visit the Helix-Core repository</p>
        </div>
    </div>
</body>
</html>`;
  }

  printConsoleSummary(report) {
    console.log('\n🎯 Test Execution Summary');
    console.log('='.repeat(50));
    console.log(`Framework Version: ${report.metadata.frameworkVersion}`);
    console.log(`Generated: ${new Date(report.metadata.generatedAt).toLocaleString()}`);
    console.log(`Duration: ${(report.summary.duration / 1000).toFixed(1)}s`);
    console.log('');
    console.log('📊 Results:');
    console.log(`   Total Tests: ${report.summary.totalTests}`);
    console.log(`   ✅ Passed: ${report.summary.passedTests}`);
    console.log(`   ❌ Failed: ${report.summary.failedTests}`);
    console.log(`   ⏭️  Skipped: ${report.summary.skippedTests}`);
    console.log(`   📈 Success Rate: ${report.summary.successRate}`);

    if (report.recommendations.length > 0) {
      console.log('\n📋 Recommendations:');
      report.recommendations.forEach((rec, index) => {
        const icon = rec.priority === 'critical' ? '🔴' :
                     rec.priority === 'high' ? '🟠' :
                     rec.priority === 'medium' ? '🔵' : '🟢';
        console.log(`   ${icon} ${rec.message}`);
      });
    }

    const status = report.summary.failedTests > 0 ? '❌ FAILED' :
                   report.summary.passedTests === report.summary.totalTests ? '✅ PASSED' : '⚠️ PARTIAL';

    console.log(`\n🏁 Final Status: ${status}`);
  }

  generateCoverageReport() {
    // This would integrate with a coverage tool like istanbul/nyc
    console.log('Coverage reporting not yet implemented');
  }

  compareReports(report1, report2) {
    // Compare two test reports for regression detection
    const comparison = {
      improvement: report2.summary.passedTests - report1.summary.passedTests,
      regression: report2.summary.failedTests - report1.summary.failedTests,
      durationChange: report2.summary.duration - report1.summary.duration
    };

    console.log('\n📊 Report Comparison');
    console.log('='.repeat(30));
    console.log(`Passed Tests Change: ${comparison.improvement >= 0 ? '+' : ''}${comparison.improvement}`);
    console.log(`Failed Tests Change: ${comparison.regression >= 0 ? '+' : ''}${comparison.regression}`);
    console.log(`Duration Change: ${comparison.durationChange >= 0 ? '+' : ''}${(comparison.durationChange / 1000).toFixed(1)}s`);

    return comparison;
  }
}

// CLI interface
if (typeof window === 'undefined' && require.main === module) {
  const generator = new TestReportGenerator();
  const args = process.argv.slice(2);

  if (args[0] === '--help' || args[0] === '-h') {
    console.log(`
Test Report Generator

Usage: node test/generate-report.js [options]

Options:
  --generate <results>    Generate report from test results
  --coverage             Generate coverage report
  --compare <file1> <file2> Compare two report files

Examples:
  node test/generate-report.js --generate '{"passed": 10, "failed": 2, "total": 12}'
  node test/generate-report.js --coverage
  node test/generate-report.js --compare report1.json report2.json
`);
    process.exit(0);
  }

  // Handle different commands
  if (args[0] === '--generate') {
    try {
      const results = JSON.parse(args[1]);
      generator.generateReport(results);
    } catch (error) {
      console.error('Error parsing test results:', error.message);
      process.exit(1);
    }
  } else if (args[0] === '--coverage') {
    generator.generateCoverageReport();
  } else if (args[0] === '--compare') {
    try {
      const report1 = JSON.parse(fs.readFileSync(args[1], 'utf8'));
      const report2 = JSON.parse(fs.readFileSync(args[2], 'utf8'));
      generator.compareReports(report1, report2);
    } catch (error) {
      console.error('Error comparing reports:', error.message);
      process.exit(1);
    }
  } else {
    console.log('Use --help for usage information');
    process.exit(1);
  }
}

export { TestReportGenerator };
