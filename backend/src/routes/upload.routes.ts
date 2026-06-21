import { Router, Response } from 'express';
import { authenticateToken, AuthRequest } from '../middleware/auth.middleware';
import { upload } from '../config/cloudinary';

const router = Router();
router.use(authenticateToken);

// Single file upload
router.post('/single', upload.single('file'), (req: AuthRequest, res: Response) => {
  if (!req.file) {
    res.status(400).json({ message: 'No file uploaded' });
    return;
  }
  const file = req.file as any;
  res.json({
    success: true,
    data: {
      url: file.path,
      publicId: file.filename,
      originalName: file.originalname,
    },
  });
});

// Multiple files upload (up to 5)
router.post('/multiple', upload.array('files', 5), (req: AuthRequest, res: Response) => {
  if (!req.files || (req.files as any[]).length === 0) {
    res.status(400).json({ message: 'No files uploaded' });
    return;
  }
  const files = (req.files as any[]).map((f) => ({
    url: f.path,
    publicId: f.filename,
    originalName: f.originalname,
  }));
  res.json({ success: true, data: files });
});

export default router;
