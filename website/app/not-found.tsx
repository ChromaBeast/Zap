import Link from "next/link";
import { LinkButton } from "@/components/link-button";

export default function NotFound() {
  return (
    <main id="main" tabIndex={-1} className="hero container">
      <h1>Page not found.</h1>
      <p className="lede">That page does not exist or has moved.</p>
      <div className="dock">
        <LinkButton href="/">Back to home</LinkButton>
        <Link href="/changelog" className="textlink">
          Changelog
        </Link>
      </div>
    </main>
  );
}
