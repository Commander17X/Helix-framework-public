#!/usr/bin/env node

/**
 * Helix-Core Framework Validator
 * Comprehensive validation script for production readiness
 */

const { execSync, spawn } = require('child_process');
const fs = require('fs');
const path = require('path');

class FrameworkValidator {
  constructor() {
    this.issues = [];
    this.warnings = [];
    this.recommendations = [];
    this.score = 100;
  }

  async validate() {
    console.log('🔍 Helix-Core Framework Validator');
    console.log('=====================================\n');

    try {
      await this.runAllValidations();

      this.generateReport();

      const status = this.issues.length > 0 ? '❌ FAILED' :
                    this.warnings.length > 5 ? '⚠️ WARNINGS' : '✅ PASSED';

      console.log(`\n🏁 Validation Status: ${status}`);
      console.log(`📊 Quality Score: ${this.score}/100`);

      if (this.issues.length === 0 && this.score >= 80) {
        console.log('\n🎉 Framework is ready for production!');
        process.exit(0);
      } else {
        console.log('\n⚠️ Framework needs attention before production deployment.');
        process.exit(1);
      }

    } catch (error) {
      console.error('❌ Validation failed:', error.message);
      process.exit(1);
    }
  }

  async runAllValidations() {
    console.log('📋 Running validation checks...\n');

    // File structure validation
    await this.validateFileStructure();

    // Configuration validation
    await this.validateConfiguration();

    // Dependency validation
    await this.validateDependencies();

    // Database schema validation
    await this.validateDatabaseSchema();

    // Build system validation
    await this.validateBuildSystem();

    // Test suite validation
    await this.validateTestSuite();

    // Security validation
    await this.validateSecurity();

    // Performance validation
    await this.validatePerformance();

    // Documentation validation
    await this.validateDocumentation();
  }

  async validateFileStructure() {
    console.log('📁 Checking file structure...');

    const requiredFiles = [
      'fxmanifest.lua',
      'README.md',
      'config.lua',
      'package.json',
      'webpack.config.js',
      'src/index.js',
      'src/App.jsx',
      'modules/player.lua',
      'modules/inventory.lua',
      'modules/jobs.lua',
      'modules/banking.lua',
      'setup.sql'
    ];

    const requiredDirs = [
      'modules',
      'src',
      'src/components',
      'src/context',
      'src/utils',
      'src/styles',
      'test',
      'nui'
    ];

    // Check files
    for (const file of requiredFiles) {
      if (!fs.existsSync(file)) {
        this.issues.push(`Missing required file: ${file}`);
        this.score -= 10;
      }
    }

    // Check directories
    for (const dir of requiredDirs) {
      if (!fs.existsSync(dir)) {
        this.issues.push(`Missing required directory: ${dir}`);
        this.score -= 5;
      }
    }

    console.log('✅ File structure validation complete');
  }

  async validateConfiguration() {
    console.log('⚙️ Checking configuration...');

    try {
      // Check fxmanifest.lua
      const manifest = fs.readFileSync('fxmanifest.lua', 'utf8');
      if (!manifest.includes('fx_version')) {
        this.issues.push('fxmanifest.lua missing fx_version');
        this.score -= 5;
      }

      // Check config.lua exists and is valid Lua
      if (fs.existsSync('config.lua')) {
        const config = fs.readFileSync('config.lua', 'utf8');
        if (!config.includes('Config =')) {
          this.warnings.push('config.lua may not be properly structured');
          this.score -= 2;
        }
      } else {
        this.issues.push('config.lua file missing');
        this.score -= 10;
      }

    } catch (error) {
      this.issues.push('Configuration validation failed: ' + error.message);
      this.score -= 5;
    }

    console.log('✅ Configuration validation complete');
  }

  async validateDependencies() {
    console.log('📦 Checking dependencies...');

    try {
      // Check package.json
      const packageJson = JSON.parse(fs.readFileSync('package.json', 'utf8'));

      const requiredDeps = ['react', 'react-dom', 'styled-components'];
      const requiredDevDeps = ['webpack', '@babel/core'];

      for (const dep of requiredDeps) {
        if (!packageJson.dependencies || !packageJson.dependencies[dep]) {
          this.issues.push(`Missing required dependency: ${dep}`);
          this.score -= 5;
        }
      }

      for (const dep of requiredDevDeps) {
        if (!packageJson.devDependencies || !packageJson.devDependencies[dep]) {
          this.warnings.push(`Missing development dependency: ${dep}`);
          this.score -= 2;
        }
      }

    } catch (error) {
      this.issues.push('Package.json validation failed: ' + error.message);
      this.score -= 5;
    }

    console.log('✅ Dependencies validation complete');
  }

  async validateDatabaseSchema() {
    console.log('🗄️ Checking database schema...');

    try {
      const schema = fs.readFileSync('setup.sql', 'utf8');

      const requiredTables = [
        'players',
        'player_inventory',
        'player_jobs',
        'player_accounts',
        'vehicles',
        'properties',
        'staff_members',
        'webstore_packages'
      ];

      for (const table of requiredTables) {
        if (!schema.includes(`CREATE TABLE IF NOT EXISTS \`${table}\``)) {
          this.issues.push(`Missing database table: ${table}`);
          this.score -= 5;
        }
      }

      // Check for foreign keys
      if (!schema.includes('CONSTRAINT `fk_')) {
        this.warnings.push('Database schema may be missing foreign key constraints');
        this.score -= 2;
      }

    } catch (error) {
      this.issues.push('Database schema validation failed: ' + error.message);
      this.score -= 5;
    }

    console.log('✅ Database schema validation complete');
  }

  async validateBuildSystem() {
    console.log('🔨 Checking build system...');

    try {
      // Check webpack config
      const webpackConfig = fs.readFileSync('webpack.config.js', 'utf8');

      if (!webpackConfig.includes('webpack.config.js') && !webpackConfig.includes('module.exports')) {
        this.issues.push('webpack.config.js appears to be invalid');
        this.score -= 10;
      }

      // Check if node_modules exists
      if (!fs.existsSync('node_modules')) {
        this.warnings.push('node_modules not found - run npm install');
        this.score -= 5;
      }

      // Try to validate build (without actually building)
      const packageJson = JSON.parse(fs.readFileSync('package.json', 'utf8'));
      if (!packageJson.scripts || !packageJson.scripts.build) {
        this.warnings.push('Build script not found in package.json');
        this.score -= 2;
      }

    } catch (error) {
      this.issues.push('Build system validation failed: ' + error.message);
      this.score -= 5;
    }

    console.log('✅ Build system validation complete');
  }

  async validateTestSuite() {
    console.log('🧪 Checking test suite...');

    try {
      // Check test directory structure
      if (!fs.existsSync('test')) {
        this.issues.push('Test directory missing');
        this.score -= 10;
        return;
      }

      const testFiles = [
        'test/index.js',
        'test/TestRunner.js',
        'test/tests/FrameworkTests.js',
        'test/run-tests.js'
      ];

      for (const file of testFiles) {
        if (!fs.existsSync(file)) {
          this.warnings.push(`Test file missing: ${file}`);
          this.score -= 2;
        }
      }

      // Check package.json test scripts
      const packageJson = JSON.parse(fs.readFileSync('package.json', 'utf8'));
      if (!packageJson.scripts || !packageJson.scripts.test) {
        this.warnings.push('Test script not configured in package.json');
        this.score -= 2;
      }

    } catch (error) {
      this.issues.push('Test suite validation failed: ' + error.message);
      this.score -= 5;
    }

    console.log('✅ Test suite validation complete');
  }

  async validateSecurity() {
    console.log('🔒 Checking security...');

    try {
      // Check for potential security issues
      const filesToCheck = ['fxmanifest.lua', 'config.lua', 'server.cfg.production'];

      for (const file of filesToCheck) {
        if (fs.existsSync(file)) {
          const content = fs.readFileSync(file, 'utf8');

          // Check for hardcoded credentials
          if (content.includes('password') && content.includes('123456')) {
            this.warnings.push(`${file} may contain default passwords`);
            this.score -= 3;
          }

          // Check for debug mode in production
          if (content.includes('debug') && content.includes('true')) {
            this.warnings.push(`${file} has debug mode enabled`);
            this.score -= 2;
          }
        }
      }

    } catch (error) {
      this.issues.push('Security validation failed: ' + error.message);
      this.score -= 5;
    }

    console.log('✅ Security validation complete');
  }

  async validatePerformance() {
    console.log('⚡ Checking performance...');

    try {
      // Check bundle size estimates
      const webpackConfig = fs.readFileSync('webpack.config.js', 'utf8');

      if (!webpackConfig.includes('optimization') || !webpackConfig.includes('splitChunks')) {
        this.warnings.push('Webpack optimization may not be configured');
        this.score -= 3;
      }

      // Check for lazy loading
      if (!webpackConfig.includes('lazy') && !webpackConfig.includes('Suspense')) {
        this.warnings.push('Lazy loading not configured for better performance');
        this.score -= 2;
      }

    } catch (error) {
      this.issues.push('Performance validation failed: ' + error.message);
      this.score -= 5;
    }

    console.log('✅ Performance validation complete');
  }

  async validateDocumentation() {
    console.log('📚 Checking documentation...');

    try {
      const docs = ['README.md', 'DEVELOPER_GUIDE.md', 'REACT_DEVELOPER_GUIDE.md'];

      for (const doc of docs) {
        if (!fs.existsSync(doc)) {
          this.warnings.push(`Documentation missing: ${doc}`);
          this.score -= 3;
        } else {
          const content = fs.readFileSync(doc, 'utf8');
          if (content.length < 1000) {
            this.warnings.push(`${doc} appears to be too short`);
            this.score -= 1;
          }
        }
      }

      // Check for installation instructions
      const readme = fs.readFileSync('README.md', 'utf8');
      if (!readme.includes('npm install') && !readme.includes('installation')) {
        this.warnings.push('README.md may be missing installation instructions');
        this.score -= 2;
      }

    } catch (error) {
      this.issues.push('Documentation validation failed: ' + error.message);
      this.score -= 5;
    }

    console.log('✅ Documentation validation complete');
  }

  generateReport() {
    console.log('\n📊 Validation Report');
    console.log('='.repeat(50));

    if (this.issues.length > 0) {
      console.log('\n❌ Critical Issues:');
      this.issues.forEach((issue, index) => {
        console.log(`   ${index + 1}. ${issue}`);
      });
    }

    if (this.warnings.length > 0) {
      console.log('\n⚠️ Warnings:');
      this.warnings.forEach((warning, index) => {
        console.log(`   ${index + 1}. ${warning}`);
      });
    }

    if (this.recommendations.length > 0) {
      console.log('\n💡 Recommendations:');
      this.recommendations.forEach((rec, index) => {
        console.log(`   ${index + 1}. ${rec}`);
      });
    }

    console.log(`\n📈 Quality Score: ${this.score}/100`);

    // Generate recommendations based on score
    if (this.score >= 90) {
      this.recommendations.push('Excellent! Framework is production-ready.');
    } else if (this.score >= 80) {
      this.recommendations.push('Good! Minor issues to address before production.');
    } else if (this.score >= 70) {
      this.recommendations.push('Fair. Address critical issues before deployment.');
    } else {
      this.recommendations.push('Poor. Major rework needed before production use.');
    }

    // Save report to file
    const report = {
      timestamp: new Date().toISOString(),
      score: this.score,
      issues: this.issues,
      warnings: this.warnings,
      recommendations: this.recommendations
    };

    const reportPath = path.join('test', 'validation-report.json');
    fs.writeFileSync(reportPath, JSON.stringify(report, null, 2));

    console.log(`\n📄 Detailed report saved to: ${reportPath}`);
  }
}

// Run validation if this file is executed directly
if (typeof window === 'undefined' && require.main === module) {
  const validator = new FrameworkValidator();
  validator.validate().catch(console.error);
}

export { FrameworkValidator };
