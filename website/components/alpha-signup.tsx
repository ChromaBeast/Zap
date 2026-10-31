"use client";

import Link from "next/link";
import { useState, type FormEvent } from "react";
import { links } from "@/app/content";

const ENDPOINT = "https://us-central1-zap-by-sheersh.cloudfunctions.net/alphaSignup";

type Status = "idle" | "sending" | "done";

export function AlphaSignup() {
  const [email, setEmail] = useState("");
  const [status, setStatus] = useState<Status>("idle");
  const [message, setMessage] = useState("");

  async function onSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const value = email.trim();
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(value)) {
      setMessage("Enter a valid email address.");
      return;
    }
    setStatus("sending");
    setMessage("");
    try {
      const res = await fetch(ENDPOINT, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ email: value }),
      });
      if (res.status === 429) throw new Error("Too many requests. Try again later.");
      if (!res.ok) throw new Error("Something went wrong. Please try again.");
      setStatus("done");
    } catch (err) {
      setStatus("idle");
      setMessage(err instanceof Error ? err.message : "Something went wrong. Please try again.");
    }
  }

  return (
    <section className="section band" id="alpha">
      <div className="container">
        <h2>Join the Android alpha</h2>
        <p className="section-lede">
          Zap is in closed testing on Google Play. Enter the email of the
          Google account you use on your Android device.
        </p>

        {status === "done" ? (
          <div className="alpha-next">
            <h3>You are on the list. Two more steps:</h3>
            <ol>
              <li>
                <Link href={links.group} target="_blank" rel="noopener noreferrer">
                  Join the zap-alpha group
                </Link>{" "}
                with that Google account.
              </li>
              <li>
                <Link href={links.optIn} target="_blank" rel="noopener noreferrer">
                  Opt in as a tester on Google Play
                </Link>
                , then install Zap.
              </li>
            </ol>
            <p>Access is added by hand, so it can take a little while to show up.</p>
          </div>
        ) : (
          <form className="alpha-form" onSubmit={onSubmit} noValidate>
            <label htmlFor="alpha-email">Google account email</label>
            <div className="alpha-row">
              <input
                id="alpha-email"
                type="email"
                autoComplete="email"
                inputMode="email"
                placeholder="you@gmail.com"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                required
              />
              <button className="btn btn-primary" type="submit" disabled={status === "sending"}>
                {status === "sending" ? "Sending..." : "Request access"}
              </button>
            </div>
            <p className="alpha-msg" role="status" aria-live="polite">
              {message}
            </p>
          </form>
        )}
      </div>
    </section>
  );
}
