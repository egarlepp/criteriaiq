/** A valid uuid that is easy to recognise in a failing test: testId(7) ends in 7. */
export function testId(n: number): string {
  return `00000000-0000-4000-8000-${String(n).padStart(12, "0")}`;
}
