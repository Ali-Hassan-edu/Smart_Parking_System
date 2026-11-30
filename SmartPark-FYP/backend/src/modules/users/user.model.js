import mongoose from 'mongoose';

const schema = new mongoose.Schema(
  {
    email: { type: String, required: true, lowercase: true, trim: true, unique: true },
    fullName: { type: String, required: true, trim: true },
    passwordHash: { type: String, required: true, select: false },
    role: {
      type: String,
      required: true,
      enum: ['driver', 'operator', 'administrator'],
      default: 'driver',
    },
    status: {
      type: String,
      required: true,
      enum: ['active', 'blocked'],
      default: 'active',
    },
  },
  { timestamps: true, collection: 'users' },
);

schema.set('toJSON', {
  versionKey: false,
  transform(_doc, ret) {
    ret.id = String(ret._id);
    delete ret._id;
    delete ret.passwordHash;
    return ret;
  },
});

export const User = mongoose.models.User || mongoose.model('User', schema);

export function publicUser(user) {
  return {
    id: String(user._id),
    email: user.email,
    fullName: user.fullName,
    role: user.role,
    status: user.status,
  };
}
