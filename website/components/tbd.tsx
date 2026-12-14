/**
 * A legal detail the owner has not supplied yet. Highlighted so it cannot ship unnoticed:
 * search the repo for "TO BE ADDED" before launch.
 */
export function Tbd({ what }: { what: string }) {
  return (
    <mark className="tbd" data-placeholder="true">
      [TO BE ADDED: {what}]
    </mark>
  );
}
