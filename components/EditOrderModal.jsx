'use client';

import { useState } from 'react';
import { Btn } from './Kit';
import { apiFetch, ApiError } from '@/lib/api';
import * as T from '@/lib/theme';

const CARD = { background: 'var(--nx-surface)', border: '1px solid var(--nx-border)', borderRadius: 12, boxShadow: '0 1px 2px rgba(20,44,66,.04), 0 10px 28px rgba(20,44,66,.055)' };

function Field({ label, name, value, onChange, type = 'text', required, helper, width = '100%' }) {
  return (
    <div style={{ minWidth: 120, width: width }}>
      <label style={{ display: 'block', marginBottom: 4, fontSize: 12.5, fontWeight: 600, color: T.TEXT_LABEL }}>{label}{required && '*'}</label>
      <input
        name={name}
        value={value || ''}
        onChange={onChange}
        type={type}
        required={required}
        style={{
          width: '100%', height: 36, padding: '0 12px',
          border: `1px solid ${T.INPUT_BORDER}`, borderRadius: 8,
          background: T.SURFACE, color: T.TEXT, fontSize: 13,
          boxSizing: 'border-box'
        }}
      />
      {helper && <div style={{ marginTop: 2, color: T.TEXT_MUTED, fontSize: 11 }}>{helper}</div>}
    </div>
  );
}

function SectionTitle({ children }) {
  return <h4 style={{ margin: '8px 0 12px', fontSize: 13, color: T.ACCENT, textTransform: 'uppercase', letterSpacing: '0.05em', borderBottom: `1px solid ${T.BORDER}`, paddingBottom: 6 }}>{children}</h4>;
}

export default function EditOrderModal({ order, onClose, onSaved }) {
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');
  const [form, setForm] = useState({
    // Customer
    customerName: order.customer_name || '',
    customerEmail: order.customer_email || '',
    customerPhone: order.customer_phone || '',
    companyName: order.customer_company_name || '',
    alternatePhone: order.customer_alternate_phone || '',
    addressLine1: order.customer_address1 || '',
    addressLine2: order.customer_address2 || '',
    customerCity: order.customer_city || '',
    customerState: order.customer_state || '',
    customerPincode: order.customer_pincode || '',
    landmark: order.customer_landmark || '',

    // Order
    paymentMode: order.payment_mode || 'prepaid',
    codAmountPaise: order.cod_amount_paise ? Math.round(order.cod_amount_paise / 100) : 0,

    // Package
    weightG: order.total_weight_g || '',
    lengthMm: order.package_length_mm || '',
    widthMm: order.package_width_mm || '',
    heightMm: order.package_height_mm || ''
  });

  const handleChange = (e) => {
    const { name, value } = e.target;
    setForm(f => ({ ...f, [name]: value }));
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    setSaving(true);
    try {
      const data = {
        customer: {
          fullName: form.customerName,
          email: form.customerEmail || undefined,
          phone: form.customerPhone,
          companyName: form.companyName || undefined,
          alternatePhone: form.alternatePhone || undefined,
          addressLine1: form.addressLine1,
          addressLine2: form.addressLine2 || undefined,
          city: form.customerCity,
          state: form.customerState,
          pincode: form.customerPincode,
          landmark: form.landmark || undefined
        },
        paymentMode: form.paymentMode,
        codAmountPaise: form.paymentMode === 'cod' ? Number(form.codAmountPaise) * 100 : 0,
        package: {
          weightG: Number(form.weightG),
          lengthMm: Number(form.lengthMm),
          widthMm: Number(form.widthMm),
          heightMm: Number(form.heightMm)
        }
      };

      await apiFetch(`/v1/orders/${order.id}/details`, {
        method: 'PATCH',
        body: data
      });

      onSaved(order.id);
      onClose();
    } catch (e) {
      // Inline, on screen: the server's reason for refusing (invalid pincode/phone, COD amount, ...).
      setError(e instanceof ApiError ? e.message : 'This order could not be saved. Please try again.');
    } finally {
      setSaving(false);
    }
  };

  return (
    <div style={{
      position: 'fixed', inset: 0, zIndex: 100,
      background: 'rgba(11,31,68,.45)', display: 'flex',
      alignItems: 'center', justifyContent: 'center', padding: 20,
      backdropFilter: 'blur(4px)'
    }}>
      <form onSubmit={handleSubmit} style={{ ...CARD, width: 'min(640px, 100%)', height: 'min(90vh, 640px)', display: 'flex', flexDirection: 'column' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: '20px 24px', borderBottom: `1px solid ${T.BORDER}`, flexShrink: 0 }}>
          <div>
            <h3 style={{ margin: 0, color: T.TEXT, fontSize: 18 }}>Edit Order Details</h3>
            <div style={{ fontSize: 12, color: T.TEXT_MUTED, marginTop: 4 }}>{order.order_number} · {order.nexgo_order_id}</div>
          </div>
          <button type="button" onClick={onClose} style={{ border: 0, background: 'transparent', color: T.TEXT_MUTED, fontSize: 24, cursor: 'pointer', padding: 4 }}>×</button>
        </div>

        <div style={{ flex: 1, minHeight: 0, overflowY: 'auto', padding: '20px 24px' }}>
          {error && <div role="alert" style={{ marginBottom: 16, padding: '9px 11px', borderRadius: 9, background: '#fef2f2', color: '#b91c1c', fontSize: 12.5, lineHeight: 1.5 }}>{error}</div>}
          <div style={{ display: 'grid', gap: 24 }}>

            <div>
              <SectionTitle>Customer Information</SectionTitle>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 16 }}>
                <Field label="Customer Name" name="customerName" value={form.customerName} onChange={handleChange} required />
                <Field label="Phone Number" name="customerPhone" type="tel" value={form.customerPhone} onChange={handleChange} required helper="10 digits starting with 6-9" />
                <Field label="Email Address" name="customerEmail" type="email" value={form.customerEmail} onChange={handleChange} />
                <Field label="Company Name" name="companyName" value={form.companyName} onChange={handleChange} />
                <Field label="Alternate Phone" name="alternatePhone" type="tel" value={form.alternatePhone} onChange={handleChange} />
              </div>
            </div>

            <div>
              <SectionTitle>Address Details</SectionTitle>
              <div style={{ display: 'grid', gap: 16 }}>
                <Field label="Address Line 1" name="addressLine1" value={form.addressLine1} onChange={handleChange} required />
                <Field label="Address Line 2 / Area" name="addressLine2" value={form.addressLine2} onChange={handleChange} />
                <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 16 }}>
                  <Field label="Landmark" name="landmark" value={form.landmark} onChange={handleChange} />
                  <Field label="Pincode" name="customerPincode" value={form.customerPincode} onChange={handleChange} required helper="6 digits" />
                </div>
                <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 16 }}>
                  <Field label="City" name="customerCity" value={form.customerCity} onChange={handleChange} required />
                  <Field label="State" name="customerState" value={form.customerState} onChange={handleChange} required />
                </div>
              </div>
            </div>

            <div>
              <SectionTitle>Package & Payment</SectionTitle>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 16, alignItems: 'start' }}>
                <div>
                  <label style={{ display: 'block', marginBottom: 4, fontSize: 12.5, fontWeight: 600, color: T.TEXT_LABEL }}>Payment Mode*</label>
                  <select
                    name="paymentMode"
                    value={form.paymentMode}
                    onChange={handleChange}
                    style={{ width: '100%', height: 36, padding: '0 8px', border: `1px solid ${T.INPUT_BORDER}`, borderRadius: 8, background: T.SURFACE, color: T.TEXT, fontSize: 13 }}
                  >
                    <option value="prepaid">Prepaid</option>
                    <option value="cod">Cash on Delivery (COD)</option>
                  </select>
                </div>
                {form.paymentMode === 'cod' && (
                  <Field label="COD Amount to Collect (₹)" name="codAmountPaise" type="number" value={form.codAmountPaise} onChange={handleChange} required />
                )}
              </div>

              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr 1fr 1fr', gap: 12, marginTop: 16 }}>
                <Field label="Weight (g)" name="weightG" type="number" value={form.weightG} onChange={handleChange} required helper="e.g. 500" />
                <Field label="Length (mm)" name="lengthMm" type="number" value={form.lengthMm} onChange={handleChange} required />
                <Field label="Width (mm)" name="widthMm" type="number" value={form.widthMm} onChange={handleChange} required />
                <Field label="Height (mm)" name="heightMm" type="number" value={form.heightMm} onChange={handleChange} required />
              </div>
            </div>

          </div>
        </div>

        <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 12, padding: '16px 24px', borderTop: `1px solid ${T.BORDER}`, background: 'var(--nx-surface-soft)', flexShrink: 0 }}>
          <Btn onClick={onClose} disabled={saving}>Cancel</Btn>
          <Btn primary loading={saving} type="submit">Save Changes</Btn>
        </div>
      </form>
    </div>
  );
}
