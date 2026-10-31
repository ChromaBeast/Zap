"use client";

import Link from "next/link";
import { useState, type FormEvent } from "react";
import { links } from "@/app/content";
import { Reveal } from "@/components/reveal";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";

const ENDPOINT = "/api/alpha-signup";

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
        <Reveal>
          <h2>Join the Android alpha</h2>
          <p className="section-lede">
            Zap for Android is in closed testing on Google Play. Enter the email
            of the Google account you use on your Android device.
          </p>
        </Reveal>

        {status === "done" ? (
          <div className="mt-8 max-w-[560px] duration-500 motion-safe:animate-in motion-safe:fade-in motion-safe:zoom-in-95">
            <h3>You are on the list. Two more steps:</h3>
            <ol className="my-4 list-decimal space-y-1.5 pl-5 text-[var(--text-secondary)]">
              <li>
                <Link
                  href={links.group}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="text-primary underline underline-offset-4"
                >
                  Join the zap-alpha group
                </Link>{" "}
                with that Google account.
              </li>
              <li>
                <Link
                  href={links.optIn}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="text-primary underline underline-offset-4"
                >
                  Opt in as a tester on Google Play
                </Link>
                , then install Zap.
              </li>
            </ol>
            <p className="text-[0.95rem] text-[var(--text-secondary)]">
              Access is added by hand, so it can take a little while to show up.
            </p>
          </div>
        ) : (
          <form className="mt-8 max-w-[520px]" onSubmit={onSubmit} noValidate>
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
                className="h-11 flex-1 rounded-[10px] px-3.5 text-base transition focus-visible:ring-primary/40"
              />
              <Button
                type="submit"
                disabled={status === "sending"}
                className="h-11 rounded-[10px] px-6 text-[0.95rem] font-semibold motion-safe:duration-200 motion-safe:hover:-translate-y-0.5 motion-safe:active:scale-[0.98]"
              >
                {status === "sending" ? "Sending..." : "Request access"}
              </Button>
            </div>
            <p
              className="mt-2.5 min-h-[1.6em] text-[0.95rem] text-[var(--text-secondary)] motion-safe:animate-in motion-safe:fade-in"
              role="status"
              aria-live="polite"
            >
              {message}
            </p>
          </form>
        )}
      </div>
    </section>
  );
}
