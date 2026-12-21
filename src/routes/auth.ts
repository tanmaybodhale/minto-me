import { Router, Request, Response } from 'express';
import { OAuth2Client } from 'google-auth-library';
import User from '../models/User';
import Order from '../models/Order';
import { sendOtp, verifyOtp, resendOtp } from '../utils/msg91';
import { signAuthToken } from '../utils/jwt';
import { attachAuthIfPresent, rejectMismatchedUid } from '../middleware/auth';

const router = Router();
router.use(attachAuthIfPresent);

const USER_PUBLIC_FIELDS = 'uid name phone email role joinedAt address addresses wishlist';
const PHONE_REGEX = /^\d{10}$/;

// Placeholder until the real Firebase/Google Cloud OAuth client ID is
// supplied — see docs/backend_api_map.md and GOOGLE_CLIENT_ID in .env.
// Verification below fails closed (clear 401) if this is still a
// placeholder, rather than silently accepting unverified tokens.
const googleClient = new OAuth2Client(process.env.GOOGLE_CLIENT_ID);

router.post('/otp/send', async (req: Request, res: Response): Promise<void> => {
  try {
    const { phone } = req.body;
    if (!phone || !PHONE_REGEX.test(phone)) {
      res.status(400).json({ success: false, message: 'Enter a valid 10-digit phone number' });
      return;
    }

    const result = await sendOtp(phone);
    if (result.type !== 'success') {
      res.status(502).json({ success: false, message: result.message || 'Failed to send OTP' });
      return;
    }

    res.json({ success: true, message: 'OTP sent successfully' });
  } catch (error) {
    console.error('Send OTP error:', error);
    res.status(500).json({ success: false, message: 'Server error while sending OTP' });
  }
});

router.post('/otp/resend', async (req: Request, res: Response): Promise<void> => {
  try {
    const { phone } = req.body;
    if (!phone || !PHONE_REGEX.test(phone)) {
      res.status(400).json({ success: false, message: 'Enter a valid 10-digit phone number' });
      return;
    }

    const result = await resendOtp(phone);
    if (result.type !== 'success') {
      res.status(502).json({ success: false, message: result.message || 'Failed to resend OTP' });
      return;
    }

    res.json({ success: true, message: 'OTP resent successfully' });
  } catch (error) {
    console.error('Resend OTP error:', error);
    res.status(500).json({ success: false, message: 'Server error while resending OTP' });
  }
});

router.post('/otp/verify', async (req: Request, res: Response): Promise<void> => {
  try {
    const { phone, otp } = req.body;
    if (!phone || !PHONE_REGEX.test(phone)) {
      res.status(400).json({ success: false, message: 'Enter a valid 10-digit phone number' });
      return;
    }
    if (!otp) {
      res.status(400).json({ success: false, message: 'OTP is required' });
      return;
    }

    const result = await verifyOtp(phone, otp);
    if (result.type !== 'success') {
      res.status(401).json({ success: false, message: result.message || 'Invalid or expired OTP' });
      return;
    }

    const user = await User.findOne({ phone }).select(USER_PUBLIC_FIELDS);

    res.json({
      success: true,
      message: 'OTP verified',
      isNewUser: !user,
      user: user || null,
      token: user ? signAuthToken({ uid: user.uid, role: user.role }) : null,
    });
  } catch (error) {
    console.error('Verify OTP error:', error);
    res.status(500).json({ success: false, message: 'Server error while verifying OTP' });
  }
});

router.post('/signup', async (req: Request, res: Response): Promise<void> => {
  try {
    const { name, phone, email, password, role, address } = req.body;
    
    console.log('Signup request received:', { name, phone, email, role, hasAddress: !!address });
    console.log('Address data:', address);

    if (!name || !phone || !password) {
      console.log('Missing required fields');
      res.status(400).json({ success: false, message: 'Please fill all required fields' });
      return;
    }

    if (!/^\d{10}$/.test(phone)) {
      console.log('Invalid phone:', phone);
      res.status(400).json({ success: false, message: 'Enter a valid 10-digit phone number' });
      return;
    }

    const existingUser = await User.findOne({ phone });
    if (existingUser) {
      console.log('User already exists:', phone);
      res.status(400).json({ success: false, message: 'Phone already registered' });
      return;
    }

    console.log('Creating new user...');
    const uid = 'SKE' + Date.now().toString().slice(-6);
    const userRole = role || 'customer';

    const newUser = new User({
      uid,
      name,
      phone,
      email: email || undefined,
      password,
      role: userRole,
      joinedAt: new Date(),
      address: address || {},
    });

    console.log('Saving user to database...');
    await newUser.save();
    console.log('User saved successfully:', newUser.uid);

    res.status(201).json({
      success: true,
      message: 'Account created successfully',
      user: {
        uid: newUser.uid,
        name: newUser.name,
        phone: newUser.phone,
        email: newUser.email,
        role: newUser.role,
        address: newUser.address,
        wishlist: newUser.wishlist || [],
      },
      token: signAuthToken({ uid: newUser.uid, role: newUser.role }),
    });
  } catch (error) {
    console.error('Signup error:', error);
    res.status(500).json({ success: false, message: 'Server error during signup' });
  }
});

router.post('/login', async (req: Request, res: Response): Promise<void> => {
  try {
    const { id, password, role } = req.body;

    if (!id || !password || !role) {
      res.status(400).json({ success: false, message: 'Please provide id, password and role' });
      return;
    }

    // Shopkeeper login (hardcoded)
    if (role === 'shopkeeper') {
      const shopkeeperUsername = process.env.SHOPKEEPER_USERNAME || 'admin';
      const shopkeeperPassword = process.env.SHOPKEEPER_PASSWORD || 'admin123';

      if ((id === shopkeeperUsername || id === '9975636622') && password === shopkeeperPassword) {
        res.json({
          success: true,
          message: 'Login successful',
          user: {
            uid: 'SHOP001',
            name: 'Shopkeeper',
            phone: '9975636622',
            role: 'shopkeeper',
          },
        });
        return;
      }

      res.status(401).json({ success: false, message: 'Invalid shopkeeper credentials' });
      return;
    }

    // Customer login
    const user = await User.findOne({
      $or: [{ phone: id }, { email: id }],
    });

    if (!user) {
      res.status(401).json({ success: false, message: 'User not found' });
      return;
    }

    const isMatch = await user.comparePassword(password);
    if (!isMatch) {
      res.status(401).json({ success: false, message: 'Wrong password' });
      return;
    }

    res.json({
      success: true,
      message: 'Login successful',
      user: {
        uid: user.uid,
        name: user.name,
        phone: user.phone,
        email: user.email,
        role: user.role,
        address: user.address,
        wishlist: user.wishlist || [],
      },
      token: signAuthToken({ uid: user.uid, role: user.role }),
    });
  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({ success: false, message: 'Server error during login' });
  }
});

// Google Sign-In. The User schema requires `phone` + `password` (used by
// every other route, including SMS OTP) and Google provides neither, so a
// brand-new Google user is NOT created here — that would mean loosening
// required fields on a live schema. Instead: an existing user (matched by
// email) gets an instant login; a new one gets `isNewUser: true` plus
// their Google name/email so the client can collect a phone number and
// finish via the existing, already-validated `/signup` endpoint.
router.post('/google', async (req: Request, res: Response): Promise<void> => {
  try {
    const { idToken } = req.body;
    if (!idToken) {
      res.status(400).json({ success: false, message: 'idToken is required' });
      return;
    }
    if (!process.env.GOOGLE_CLIENT_ID || process.env.GOOGLE_CLIENT_ID === 'REPLACE_WITH_REAL_GOOGLE_OAUTH_CLIENT_ID') {
      res.status(503).json({ success: false, message: 'Google Sign-In is not configured on the server yet' });
      return;
    }

    let payload;
    try {
      const ticket = await googleClient.verifyIdToken({ idToken, audience: process.env.GOOGLE_CLIENT_ID });
      payload = ticket.getPayload();
    } catch (verifyError) {
      console.error('Google token verification failed:', verifyError);
      res.status(401).json({ success: false, message: 'Invalid Google token' });
      return;
    }

    if (!payload?.email) {
      res.status(400).json({ success: false, message: 'Google account has no email' });
      return;
    }

    const user = await User.findOne({ email: payload.email }).select(USER_PUBLIC_FIELDS);

    if (!user) {
      res.json({
        success: true,
        message: 'No account found for this Google email — complete signup to continue',
        isNewUser: true,
        user: null,
        googleProfile: { name: payload.name || '', email: payload.email },
      });
      return;
    }

    res.json({
      success: true,
      message: 'Login successful',
      isNewUser: false,
      user,
      token: signAuthToken({ uid: user.uid, role: user.role }),
    });
  } catch (error) {
    console.error('Google sign-in error:', error);
    res.status(500).json({ success: false, message: 'Server error during Google sign-in' });
  }
});

router.post('/admin-login', async (req: Request, res: Response): Promise<void> => {
  try {
    const { username, password } = req.body;

    if (!username || !password) {
      res.status(400).json({ success: false, message: 'Please provide username and password' });
      return;
    }

    const shopkeeperUsername = process.env.SHOPKEEPER_USERNAME || 'admin';
    const shopkeeperPassword = process.env.SHOPKEEPER_PASSWORD || 'admin123';

    if (username === shopkeeperUsername && password === shopkeeperPassword) {
      res.json({
        success: true,
        message: 'Admin login successful',
        user: {
          uid: 'SHOP001',
          name: 'Admin',
          phone: '9975636622',
          role: 'shopkeeper',
        },
      });
      return;
    }

    res.status(401).json({ success: false, message: 'Invalid admin credentials' });
  } catch (error) {
    console.error('Admin login error:', error);
    res.status(500).json({ success: false, message: 'Server error during admin login' });
  }
});

router.get('/users', async (req: Request, res: Response): Promise<void> => {
  try {
    const users = await User.find({ role: 'customer' })
      .select(USER_PUBLIC_FIELDS)
      .sort({ joinedAt: -1 });
    res.json({ success: true, users });
  } catch (error) {
    console.error('Get users error:', error);
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

router.put('/profile', async (req: Request, res: Response): Promise<void> => {
  try {
    const { uid, name, address } = req.body;

    if (!uid) {
      res.status(400).json({ success: false, message: 'User ID required' });
      return;
    }
    if (rejectMismatchedUid(req, res, uid)) return;

    const updates: Record<string, unknown> = {};

    if (typeof name === 'string') {
      const trimmedName = name.trim();
      if (!trimmedName) {
        res.status(400).json({ success: false, message: 'Name cannot be empty' });
        return;
      }
      updates.name = trimmedName;
    }

    if (address && typeof address === 'object') {
      updates.address = address;
    }

    if (Object.keys(updates).length === 0) {
      res.status(400).json({ success: false, message: 'No valid profile fields provided' });
      return;
    }

    const user = await User.findOneAndUpdate(
      { uid, role: 'customer' },
      updates,
      { new: true }
    ).select(USER_PUBLIC_FIELDS);

    if (!user) {
      res.status(404).json({ success: false, message: 'User not found' });
      return;
    }

    res.json({ success: true, user });
  } catch (error) {
    console.error('Update profile error:', error);
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

router.put('/address', async (req: Request, res: Response): Promise<void> => {
  try {
    const { uid, address } = req.body;
    if (!uid || !address) {
      res.status(400).json({ success: false, message: 'User ID and address required' });
      return;
    }
    if (rejectMismatchedUid(req, res, uid)) return;
    const user = await User.findOneAndUpdate(
      { uid },
      { address },
      { new: true }
    ).select(USER_PUBLIC_FIELDS);
    if (!user) {
      res.status(404).json({ success: false, message: 'User not found' });
      return;
    }
    res.json({ success: true, user });
  } catch (error) {
    console.error('Update address error:', error);
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

// Add or replace an address in the addresses array
router.put('/addresses', async (req: Request, res: Response): Promise<void> => {
  try {
    const { uid, address, index } = req.body;
    if (!uid || !address) {
      res.status(400).json({ success: false, message: 'User ID and address required' });
      return;
    }
    if (rejectMismatchedUid(req, res, uid)) return;
    const user = await User.findOne({ uid });
    if (!user) {
      res.status(404).json({ success: false, message: 'User not found' });
      return;
    }
    if (!user.addresses) user.addresses = [];
    if (typeof index === 'number' && index >= 0 && index < user.addresses.length) {
      // Replace existing address at index
      user.addresses[index] = address;
    } else {
      // Add new address
      user.addresses.push(address);
    }
    // Also update primary address to the latest one if none set
    if (!user.address) user.address = address;
    await user.save();
    const updated = await User.findOne({ uid }).select(USER_PUBLIC_FIELDS);
    res.json({ success: true, user: updated });
  } catch (error) {
    console.error('Update addresses error:', error);
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

// Delete an address from addresses array
router.delete('/addresses', async (req: Request, res: Response): Promise<void> => {
  try {
    const { uid, index } = req.body;
    if (uid === undefined || index === undefined) {
      res.status(400).json({ success: false, message: 'uid and index required' });
      return;
    }
    if (rejectMismatchedUid(req, res, uid)) return;
    const user = await User.findOne({ uid });
    if (!user) {
      res.status(404).json({ success: false, message: 'User not found' });
      return;
    }
    if (user.addresses && index >= 0 && index < user.addresses.length) {
      user.addresses.splice(index, 1);
      await user.save();
    }
    const updated = await User.findOne({ uid }).select(USER_PUBLIC_FIELDS);
    res.json({ success: true, user: updated });
  } catch (error) {
    console.error('Delete address error:', error);
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

router.delete('/users/:uid', async (req: Request, res: Response): Promise<void> => {
  try {
    const { uid } = req.params;
    if (!uid) {
      res.status(400).json({ success: false, message: 'User ID required' });
      return;
    }
    if (rejectMismatchedUid(req, res, uid)) return;

    const user = await User.findOneAndDelete({ uid, role: 'customer' });
    if (!user) {
      res.status(404).json({ success: false, message: 'User not found' });
      return;
    }

    await Order.deleteMany({ uid });

    res.json({ success: true, message: 'User removed from platform' });
  } catch (error) {
    console.error('Delete user error:', error);
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

// Toggle wishlist — add if not present, remove if already in list
router.post('/wishlist/toggle', async (req: Request, res: Response): Promise<void> => {
  try {
    const { uid, productId } = req.body;
    if (!uid || !productId) {
      res.status(400).json({ success: false, message: 'uid and productId required' });
      return;
    }
    if (rejectMismatchedUid(req, res, uid)) return;
    const user = await User.findOne({ uid });
    if (!user) {
      res.status(404).json({ success: false, message: 'User not found' });
      return;
    }
    if (!user.wishlist) user.wishlist = [];
    const idx = user.wishlist.indexOf(productId);
    if (idx === -1) {
      user.wishlist.push(productId);
    } else {
      user.wishlist.splice(idx, 1);
    }
    await user.save();
    const updated = await User.findOne({ uid }).select(USER_PUBLIC_FIELDS);
    res.json({ success: true, wishlist: updated?.wishlist || [], added: idx === -1 });
  } catch (error) {
    console.error('Wishlist toggle error:', error);
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

// GET wishlist product IDs for a user
router.get('/wishlist/:uid', async (req: Request, res: Response): Promise<void> => {
  try {
    const { uid } = req.params;
    const user = await User.findOne({ uid }).select('wishlist');
    if (!user) {
      res.status(404).json({ success: false, message: 'User not found' });
      return;
    }
    res.json({ success: true, wishlist: user.wishlist || [] });
  } catch (error) {
    console.error('Get wishlist error:', error);
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

export default router;
