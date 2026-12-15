import { buttonVariants } from "@/components/ui/button";
import { cn } from "@/lib/utils";

export function SiteHeader() {
  return (
    <header className="absolute inset-x-0 top-0 z-20">
      <div className="mx-auto flex max-w-6xl items-center justify-between px-5 py-5 sm:px-8">
        <a
          href="#top"
          className="font-[family-name:var(--font-display)] text-lg font-semibold tracking-tight text-foreground"
        >
          DroidDeck <span className="text-steam">iOS</span>
        </a>
        <nav className="flex items-center gap-2 sm:gap-3">
          <a
            href="#reality"
            className={cn(buttonVariants({ variant: "ghost", size: "sm" }))}
          >
            Reality
          </a>
          <a
            href="#build"
            className={cn(
              buttonVariants({ variant: "ghost", size: "sm" }),
              "hidden sm:inline-flex",
            )}
          >
            Build IPA
          </a>
          <a href="#build" className={cn(buttonVariants({ size: "sm" }))}>
            Get started
          </a>
        </nav>
      </div>
    </header>
  );
}
