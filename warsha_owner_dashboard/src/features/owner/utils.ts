export function downloadCsv(data: Blob, fileName: string) {
  const anchor = document.createElement('a');
  anchor.href = URL.createObjectURL(data);
  anchor.download = fileName;
  anchor.click();
  URL.revokeObjectURL(anchor.href);
}
