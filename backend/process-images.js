// Script to process images: convert to JPG, crop to square, maintain aspect ratio
// Requires: npm install sharp

const sharp = require('sharp');
const fs = require('fs');
const path = require('path');

const imagesDir = path.join(__dirname, 'assets/images/equipment');

async function processImages() {
  try {
    console.log('🖼️  Processing images to prevent distortion...\n');

    const files = fs.readdirSync(imagesDir);
    
    for (const file of files) {
      const filePath = path.join(imagesDir, file);
      const ext = path.extname(file).toLowerCase();
      
      // Skip if not an image
      if (!['.jpg', '.jpeg', '.png'].includes(ext)) continue;
      
      console.log(`Processing: ${file}`);
      
      // Get image metadata
      const metadata = await sharp(filePath).metadata();
      const { width, height } = metadata;
      
      console.log(`  Original: ${width}x${height}`);
      
      // Calculate square crop (take smaller dimension)
      const size = Math.min(width, height);
      
      // Calculate crop position (center)
      const left = Math.floor((width - size) / 2);
      const top = Math.floor((height - size) / 2);
      
      // Process: crop to square, resize to 1200x1200, convert to JPG
      const outputFile = file.replace(/\.(png|jpeg?)$/i, '.jpg');
      const outputPath = path.join(imagesDir, outputFile);
      
      await sharp(filePath)
        .extract({ left, top, width: size, height: size })
        .resize(1200, 1200, {
          fit: 'cover',
          position: 'center'
        })
        .jpeg({ quality: 85 })
        .toFile(outputPath + '.tmp');
      
      // Replace original
      fs.renameSync(outputPath + '.tmp', outputPath);
      
      // Delete PNG if converted
      if (ext === '.png' && outputFile !== file) {
        fs.unlinkSync(filePath);
      }
      
      console.log(`  ✅ Saved: ${outputFile} (1200x1200, square, no distortion)\n`);
    }
    
    console.log('✅ All images processed successfully!');
    console.log('📐 All images are now 1200x1200 square (1:1 aspect ratio)');
    console.log('🚫 No images will be distorted (gepeng) in the app!');
    
  } catch (error) {
    console.error('❌ Error:', error.message);
  }
}

processImages();
