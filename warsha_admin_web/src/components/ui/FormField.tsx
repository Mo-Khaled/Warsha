import type { ReactNode } from 'react';
import { C } from './tokens';

interface FormFieldProps {
  label:     string;
  required?: boolean;
  hint?:     string;
  error?:    string;
  children:  ReactNode;
}

export function FormField({ label, required, hint, error, children }: FormFieldProps) {
  return (
    <div className="flex flex-col gap-1.5">
      <label style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>
        {label}
        {required && <span style={{ color: C.error }}> *</span>}
      </label>
      {children}
      {hint  && !error && <p style={{ color: C.textMuted, fontSize: 12 }}>{hint}</p>}
      {error &&           <p style={{ color: C.error,     fontSize: 12 }}>{error}</p>}
    </div>
  );
}
