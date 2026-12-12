"use client";

import Link from "next/link";
import { useEffect, useRef, useState, type FormEvent } from "react";
import { links } from "@/app/content";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";

const ENDPOINT = "/api/alpha-signup";

type Status = "idle" | "sending" | "done";

export function AlphaSignup() {
  const [email, setEmail] = useState("");
  const [status, setStatus] = useState<Status>("idle");
  const [message, setMessage] = useState("");
  const [invalid, setInvalid] = useState(false);
  const doneHeading = useRef<HTMLHeadingElement>(null);

  useEffect(() => {
    if (status === "done") doneHeading.current?.focus();
  }, [status]);

  async function onSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const value = email.trim();
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(value)) {
      setMessage("Enter a valid email address.");
      setInvalid(true);
      return;
    }
    setStatus("sending");
    setMessage("");
    setInvalid(false);
    try {
      const res = await fetch(ENDPOINT, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ email: value }),
      });
      if (res.status === 429) throw new Error("Too many requests. Try again later.");
      if (res.status === 400) throw new Error("That email address was not accepted. Check it and try again.");
      if (!res.ok) throw new Error("Something went wrong. Please try again.");
      setStatus("done");
    } catch (err) {
      setStatus("idle");
      setInvalid(true);
      setMessage(err instanceof Error ? err.message : "Something went wrong. Please try again.");
    }
  }

  return (
    <section className="section" id="alpha" aria-labelledby="alpha-title">
      <div className="container row">
        <div className="side">
          <h2 id="alpha-title">Join the Android alpha</h2>
          <p className="section-lede">
            Zap for Android is in closed testing on Google Play. Enter the email
            of the Google account you use on your Android device.
          </p>
        </div>
        <div>

        {status === "done" ? (
          <div className="max-w-[560px]" role="status">
            <h3
              ref={doneHeading}
              tabIndex={-1}
              className="alpha-done text-base font-semibold text-foreground"
            >
              Request received for <span className="font-mono text-primary">{email}</span>
            </h3>
            <p className="mt-2 text-sm text-[var(--text-secondary)] leading-relaxed">
              We review and whitelist tester accounts daily. As soon as your Google account is added to the Closed Testing track, we will email your direct Google Play installation steps to your inbox.
            </p>
          </div>
        ) : (
          <form className="max-w-[520px]" onSubmit={onSubmit} noValidate>
            <label htmlFor="alpha-email" className="mb-2 block text-sm text-[var(--text-secondary)]">
              Google account email
            </label>
            <div className="flex flex-col gap-3 sm:flex-row">
              <Input
                id="alpha-email"
                type="email"
                autoComplete="email"
                inputMode="email"
                placeholder="you@gmail.com"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                required
                aria-invalid={invalid}
                aria-describedby={invalid ? "alpha-message alpha-consent" : "alpha-consent"}
                className="h-11 flex-1 rounded-[10px] px-3.5 text-base transition focus-visible:ring-primary/40"
              />
              <Button
                type="submit"
                disabled={status === "sending"}
                className="h-11 rounded-[10px] px-6 text-[0.95rem] font-semibold"
              >
                {status === "sending" ? "Sending..." : "Request access"}
              </Button>
            </div>
            <p id="alpha-message" className="field-error" role="status" aria-live="polite">
              {message}
            </p>
            <p id="alpha-consent" className="field-note">
              We use your email only to give you tester access on Google Play.
              See the <Link href="/privacy">privacy policy</Link>.
            </p>
          </form>
        )}
        </div>
      </div>
    </section>
  );
}
