import mongoose from 'mongoose';

const schema = new mongoose.Schema(
  {
    actorId: { type: String, required: true },
    action: { type: String, required: true },
    entityType: { type: String, required: true },
    entityId: { type: String, required: true },
    recordedAt: { type: Date, required: true },
  },
  { timestamps: true, collection: 'audit_logs' },
);

schema.set('toJSON', {
  versionKey: false,
  transform(_doc, ret) {
    ret.id = String(ret._id);
    delete ret._id;
    return ret;
  },
});

export const AuditLog =
  mongoose.models.AuditLog || mongoose.model('AuditLog', schema);
