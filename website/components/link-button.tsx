import Link from "next/link";
import type { ReactNode } from "react";
import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";

type LinkButtonProps = {
  href: string;
  children: ReactNode;
  variant?: "default" | "outline";
  small?: boolean;
  external?: boolean;
  className?: string;
};

const motion =
  "motion-safe:hover:-translate-y-0.5 motion-safe:active:translate-y-0 motion-safe:active:scale-[0.98] motion-safe:duration-200";

export function LinkButton({
  href,
  children,
  variant = "default",
  small = false,
  external = false,
  className,
}: LinkButtonProps) {
  return (
    <Button
      nativeButton={false}
      variant={variant}
      className={cn(
        motion,
        small ? "h-9 px-4 text-sm" : "h-11 rounded-[10px] px-6 text-[0.95rem] font-semibold",
        className,
      )}
      render={
        <Link
          href={href}
          {...(external ? { target: "_blank", rel: "noopener noreferrer" } : {})}
        />
      }
    >
      {children}
    </Button>
  );
}
