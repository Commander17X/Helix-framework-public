const fs = require('fs');
const path = require('path');

try {
    const archiver = require('archiver');
    const packageJson = require('../package.json');

    // Configuration
    const VERSION = packageJson.version;
    const ARTIFACT_NAME = `helix-core-v${VERSION}-stable`;
    const OUTPUT_DIR = path.join(__dirname, '..', '..', '..', 'artifacts');
    const SOURCE_DIR = path.join(__dirname, '..');

    console.log(`Source directory: ${SOURCE_DIR}`);
    console.log(`Output directory: ${OUTPUT_DIR}`);

    // Ensure output directory exists
    if (!fs.existsSync(OUTPUT_DIR)) {
        fs.mkdirSync(OUTPUT_DIR, { recursive: true });
        console.log(`Created output directory: ${OUTPUT_DIR}`);
    }

    const outputPath = path.join(OUTPUT_DIR, `${ARTIFACT_NAME}.zip`);

    console.log(`Building Helix-Core artifact: ${ARTIFACT_NAME}`);
    console.log(`Output: ${outputPath}`);
    console.log(`Version: ${VERSION}`);

    // Create a file to stream archive data to
    const output = fs.createWriteStream(outputPath);
    const archive = archiver('zip', {
        zlib: { level: 9 } // Sets the compression level
    });

    // Listen for all archive data to be written
    output.on('close', () => {
        console.log(`✅ Artifact created successfully!`);
        console.log(`📦 Size: ${(archive.pointer() / 1024 / 1024).toFixed(2)} MB`);
        console.log(`📁 Location: ${outputPath}`);
        console.log(`🌐 Download URL: https://axis-labs.net/FIVEM/artifact/${ARTIFACT_NAME}.zip`);
    });

    // Handle warnings
    archive.on('warning', (err) => {
        if (err.code === 'ENOENT') {
            console.warn('Warning:', err);
        } else {
            throw err;
        }
    });

    // Handle errors
    archive.on('error', (err) => {
        throw err;
    });

    // Pipe archive data to the file
    archive.pipe(output);

    // Add files to the archive
    console.log('📋 Adding files to artifact...');

    // Core resource files
    const filesToInclude = [
        'fxmanifest.lua',
        'config.lua',
        'client/',
        'server/',
        'modules/',
        'nui/',
        'sql/',
        'setup.sql',
        'README.md',
        'DEVELOPER_GUIDE.md',
        'INSTALL_CHECKLIST.md',
        'REACT_DEVELOPER_GUIDE.md',
        'server.cfg.example',
        'server.cfg.production',
        'package.json',
        'webpack.config.js',
        'postcss.config.js',
        'update_components.bat',
        'validate-framework.js'
    ];

    // Add each file/directory
    filesToInclude.forEach(file => {
        const fullPath = path.join(SOURCE_DIR, file);
        if (fs.existsSync(fullPath)) {
            const stat = fs.statSync(fullPath);
            if (stat.isDirectory()) {
                archive.directory(fullPath, file);
                console.log(`  📁 Added directory: ${file}`);
            } else {
                archive.file(fullPath, { name: file });
                console.log(`  📄 Added file: ${file}`);
            }
        } else {
            console.log(`  ⚠️  Skipped (not found): ${file}`);
        }
    });

    // Add test directory (optional)
    const testDir = path.join(SOURCE_DIR, 'test');
    if (fs.existsSync(testDir)) {
        archive.directory(testDir, 'test');
        console.log(`  📁 Added directory: test/`);
    }

    // Add src directory (source code)
    const srcDir = path.join(SOURCE_DIR, 'src');
    if (fs.existsSync(srcDir)) {
        archive.directory(srcDir, 'src');
        console.log(`  📁 Added directory: src/`);
    }

    // Create a metadata file
    const metadata = {
        name: 'Helix-Core',
        version: VERSION,
        label: 'stable',
        buildDate: new Date().toISOString(),
        description: 'Complete FiveM server framework with React NUI',
        author: 'Helix-Core Team',
        files: filesToInclude,
        downloadUrl: `https://axis-labs.net/FIVEM/artifact/${ARTIFACT_NAME}.zip`
    };

    archive.append(JSON.stringify(metadata, null, 2), { name: 'artifact-metadata.json' });
    console.log(`  📋 Added metadata file`);

    // Finalize the archive
    archive.finalize();

} catch (error) {
    console.error('❌ Error building artifact:', error.message);
    console.error(error.stack);
    process.exit(1);
}
