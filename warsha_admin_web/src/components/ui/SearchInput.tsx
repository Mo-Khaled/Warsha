import { Search, X } from 'lucide-react';
import { C } from './tokens';

interface SearchInputProps {
  value: string;
  onChange: (v: string) => void;
  placeholder?: string;
  width?: number;
}

export function SearchInput({
  value,
  onChange,
  placeholder = 'Search…',
  width = 280,
}: SearchInputProps) {
  return (
    <div
      className="flex items-center gap-2 rounded-lg border bg-white px-3"
      style={{
        width,
        height:     40,
        borderColor: C.border,
        boxShadow:  '0 1px 2px rgba(0,0,0,0.04)',
      }}
    >
      <Search size={15} color={C.textMuted} strokeWidth={2} className="shrink-0" />
      <input
        value={value}
        onChange={(e) => onChange(e.target.value)}
        placeholder={placeholder}
        className="w-full bg-transparent outline-none"
        style={{ color: C.text, fontSize: 13 }}
      />
      {value && (
        <button onClick={() => onChange('')} className="shrink-0">
          <X size={13} color={C.textMuted} strokeWidth={2} />
        </button>
      )}
    </div>
  );
}
