const { S3Client, PutObjectCommand, GetObjectCommand } = require('@aws-sdk/client-s3');
const { getSignedUrl } = require('@aws-sdk/s3-request-presigner');
const multer = require('multer');
const multerS3 = require('multer-s3');
const path = require('path');
const fs = require('fs');

let s3Client = null;

if (process.env.AWS_ACCESS_KEY_ID && process.env.AWS_SECRET_ACCESS_KEY && process.env.AWS_S3_BUCKET) {
  s3Client = new S3Client({
    region: process.env.AWS_REGION || 'ap-south-1',
    credentials: {
      accessKeyId: process.env.AWS_ACCESS_KEY_ID,
      secretAccessKey: process.env.AWS_SECRET_ACCESS_KEY,
    },
  });
} else {
  console.warn('⚠️ S3 NOT initialized: AWS credentials missing. File uploads will use local mock path.');
}

// Ensure local uploads directory exists
const localUploadPath = path.join(__dirname, '../uploads');
if (!fs.existsSync(localUploadPath)) {
  fs.mkdirSync(localUploadPath, { recursive: true });
}

// Dynamic storage engine based on S3 availability
const storage = s3Client ? multerS3({
  s3: s3Client,
  bucket: process.env.AWS_S3_BUCKET,
  metadata: function (req, file, cb) {
    cb(null, { fieldName: file.fieldname });
  },
  key: function (req, file, cb) {
    const ext = path.extname(file.originalname);
    cb(null, `uploads/${Date.now().toString()}_${Math.floor(Math.random() * 1000)}${ext}`);
  }
}) : multer.diskStorage({
  destination: function (req, file, cb) {
    cb(null, localUploadPath);
  },
  filename: function (req, file, cb) {
    const ext = path.extname(file.originalname);
    cb(null, `${Date.now()}_${Math.floor(Math.random() * 1000)}${ext}`);
  }
});

const upload = multer({ 
  storage: storage,
  limits: { fileSize: 50 * 1024 * 1024 }, // 50MB limit
});

const getFileUrl = async (key) => {
  if (!key) return null;
  
  // If it's a local file path (starts with /uploads/)
  if (key.startsWith('/uploads/')) {
    return key;
  }

  // If S3 is active, generate presigned URL for secure access
  if (s3Client) {
    try {
      const command = new GetObjectCommand({
        Bucket: process.env.AWS_S3_BUCKET,
        Key: key,
      });
      // URL expires in 1 hour
      return await getSignedUrl(s3Client, command, { expiresIn: 3600 });
    } catch (error) {
      console.error('Error generating presigned URL:', error);
      return key; // Fallback to raw key
    }
  }

  return key;
};

module.exports = {
  upload,
  getFileUrl,
};
