const fs = require('fs');
const path = require('path');

console.log('Starting test build script...');
syntax error here

try {
    const packageJson = require('../package.json');
    console.log('Package.json loaded:', packageJson.name);

    const VERSION = packageJson.version;
    const ARTIFACT_NAME = `helix-core-v${VERSION}-stable`;
    const OUTPUT_DIR = path.join(__dirname, '..', '..', '..', 'artifacts');

    console.log('Version:', VERSION);
    console.log('Artifact name:', ARTIFACT_NAME);
    console.log('Output dir:', OUTPUT_DIR);

    if (!fs.existsSync(OUTPUT_DIR)) {
        fs.mkdirSync(OUTPUT_DIR, { recursive: true });
        console.log('Created output directory');
    } else {
        console.log('Output directory already exists');
    }

    const testFile = path.join(OUTPUT_DIR, 'test.txt');
    fs.writeFileSync(testFile, 'Test file created at ' + new Date().toISOString());
    console.log('Test file created:', testFile);

} catch (error) {
    console.error('Error:', error.message);
    console.error(error.stack);
}
