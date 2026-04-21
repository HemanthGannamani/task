const { S3Client, PutObjectCommand, GetObjectCommand, DeleteObjectCommand } = require("@aws-sdk/client-s3");
const { getSignedUrl } = require("@aws-sdk/s3-request-presigner");
const fs = require('fs');

let s3Client = null;

if (process.env.AWS_ACCESS_KEY_ID && process.env.AWS_SECRET_ACCESS_KEY) {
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

const uploadFile = async (file) => {
  if (!s3Client) {
    console.log(`[MOCK S3] Uploading ${file.originalname} to local mock path...`);
    // Return a mock path or throw error depending on app requirements
    // For now, let's pretend it worked and return a fake key
    return `mock_${Date.now()}-${file.originalname}`;
  }
  const fileStream = fs.createReadStream(file.path);
  const uploadParams = {
    Bucket: process.env.AWS_S3_BUCKET,
    Body: fileStream,
    Key: `uploads/${Date.now()}-${file.originalname}`,
    ContentType: file.mimetype,
  };

  const command = new PutObjectCommand(uploadParams);
  await s3Client.send(command);

  // Clean up local temp file
  fs.unlinkSync(file.path);

  return uploadParams.Key;
};

const getPresignedUrl = async (key) => {
  const command = new GetObjectCommand({
    Bucket: process.env.AWS_S3_BUCKET,
    Key: key,
  });

  return await getSignedUrl(s3Client, command, { expiresIn: 3600 }); // 1 hour expiry
};

const deleteFile = async (key) => {
  const deleteParams = {
    Bucket: process.env.AWS_S3_BUCKET,
    Key: key,
  };

  const command = new DeleteObjectCommand(deleteParams);
  return await s3Client.send(command);
};

module.exports = {
  uploadFile,
  getPresignedUrl,
  deleteFile
};
