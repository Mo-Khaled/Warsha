import { C } from './tokens';

interface TablePaginationProps {
  page:       number;
  totalPages: number;
  totalItems: number;
  pageSize:   number;
  onPage:     (p: number) => void;
}

export function TablePagination({
  page,
  totalPages,
  totalItems,
  pageSize,
  onPage,
}: TablePaginationProps) {
  if (totalPages <= 1) return null;

  const from = (page - 1) * pageSize + 1;
  const to   = Math.min(page * pageSize, totalItems);

  // Build smart page list with ellipsis
  const pages: (number | '…')[] = [];
  for (let p = 1; p <= totalPages; p++) {
    if (p === 1 || p === totalPages || Math.abs(p - page) <= 1) {
      pages.push(p);
    } else if (pages[pages.length - 1] !== '…') {
      pages.push('…');
    }
  }

  return (
    <div
      className="flex items-center justify-between border-t px-5 py-3"
      style={{ borderColor: C.border }}
    >
      <span style={{ color: C.textSecond, fontSize: 13 }}>
        Showing {from}–{to} of {totalItems.toLocaleString()}
      </span>

      <div className="flex items-center gap-1.5">
        <button
          onClick={() => onPage(page - 1)}
          disabled={page === 1}
          className="flex h-8 w-8 items-center justify-center rounded-md border"
          style={{
            borderColor:     C.border,
            backgroundColor: C.surface,
            color:           page === 1 ? C.textDisabled : C.textSecond,
          }}
        >
          ‹
        </button>

        {pages.map((p, i) =>
          p === '…' ? (
            <span key={`e${i}`} style={{ color: C.textMuted, fontSize: 13, padding: '0 2px' }}>
              …
            </span>
          ) : (
            <button
              key={p}
              onClick={() => onPage(p as number)}
              className="flex h-8 min-w-8 items-center justify-center rounded-md border px-2"
              style={{
                borderColor:     p === page ? C.accent : C.border,
                backgroundColor: p === page ? C.accent : C.surface,
                color:           p === page ? '#FFFFFF' : C.textSecond,
                fontSize:        13,
                fontWeight:      p === page ? 600 : 500,
              }}
            >
              {p}
            </button>
          ),
        )}

        <button
          onClick={() => onPage(page + 1)}
          disabled={page === totalPages}
          className="flex h-8 w-8 items-center justify-center rounded-md border"
          style={{
            borderColor:     C.border,
            backgroundColor: C.surface,
            color:           page === totalPages ? C.textDisabled : C.textSecond,
          }}
        >
          ›
        </button>
      </div>
    </div>
  );
}
