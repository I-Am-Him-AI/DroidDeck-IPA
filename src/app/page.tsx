import { Alert, AlertDescription, AlertTitle } from "@/components/ui/alert";
import { Badge } from "@/components/ui/badge";
import { buttonVariants } from "@/components/ui/button";
import {
  Accordion,
  AccordionContent,
  AccordionItem,
  AccordionTrigger,
} from "@/components/ui/accordion";
import { SiteHeader } from "@/components/site-header";
import {
  ANDROID_RELEASE,
  blockers,
  buildSteps,
  phases,
} from "@/lib/port-data";
import { cn } from "@/lib/utils";
import { AlertTriangle, ArrowRight, GitFork, Smartphone } from "lucide-react";

export default function HomePage() {
  return (
    <main id="top" className="flex-1">
      <section className="relative min-h-[100svh] overflow-hidden hero-atmosphere">
        <div className="pointer-events-none absolute inset-0 hero-grid" aria-hidden />
        <div
          className="pointer-events-none absolute inset-x-0 top-[42%] h-px scan-line bg-gradient-to-r from-transparent via-steam/60 to-transparent"
          aria-hidden
        />
        <SiteHeader />

        <div className="relative z-10 mx-auto flex min-h-[100svh] max-w-6xl flex-col justify-end px-5 pb-16 pt-28 sm:justify-center sm:px-8 sm:pb-24 sm:pt-24">
          <p className="animate-rise font-[family-name:var(--font-display)] text-4xl font-bold tracking-tight text-foreground sm:text-6xl md:text-7xl">
            DroidDeck
            <span className="block text-steam">iOS</span>
          </p>
          <h1 className="animate-rise-delay-1 mt-5 max-w-2xl font-[family-name:var(--font-display)] text-xl font-semibold leading-snug text-foreground/95 sm:text-3xl">
            You cannot turn the Android APK into an IPA.
          </h1>
          <p className="animate-rise-delay-2 mt-4 max-w-xl text-base leading-relaxed text-muted-foreground sm:text-lg">
            LunaDL cleared a community iOS fork. This repo is that fork starter:
            a SwiftUI shell you can build into an IPA on a Mac, plus the honest
            map of what stock iPhone can and cannot run.
          </p>
          <div className="animate-rise-delay-2 mt-8 flex flex-wrap gap-3">
            <a href="#build" className={cn(buttonVariants({ size: "lg" }))}>
              Build the shell IPA
              <ArrowRight data-icon="inline-end" />
            </a>
            <a
              href={ANDROID_RELEASE.releaseUrl}
              target="_blank"
              rel="noreferrer"
              className={cn(buttonVariants({ size: "lg", variant: "outline" }))}
            >
              Android {ANDROID_RELEASE.version}
            </a>
          </div>
        </div>
      </section>

      <section id="reality" className="border-t border-border bg-panel">
        <div className="mx-auto max-w-6xl px-5 py-16 sm:px-8 sm:py-20">
          <Badge variant="secondary" className="mb-4">
            Straight answer
          </Badge>
          <h2 className="max-w-3xl font-[family-name:var(--font-display)] text-3xl font-semibold tracking-tight sm:text-4xl">
            APK → IPA converters do not work for DroidDeck.
          </h2>
          <p className="mt-4 max-w-2xl text-muted-foreground sm:text-lg">
            Official FAQ on droid-deck.dev: there is no iPhone version.
            DroidDeck is a Kotlin/Android host around Linux Steam, ARM64
            Proton, FEX, and Vulkan. Repacking the APK cannot invent those
            layers on iOS.
          </p>

          <Alert className="mt-8 max-w-3xl border-steam/30 bg-secondary/60">
            <AlertTriangle />
            <AlertTitle>Permission you already have</AlertTitle>
            <AlertDescription>
              Maintainers said go ahead, check GitHub licensing (GPL-3.0), and
              feel free to fork for iOS or open a PR. This project follows that
              path — a separate iOS fork, not a magical APK conversion.
            </AlertDescription>
          </Alert>

          <div className="mt-12 grid gap-8 sm:grid-cols-2">
            {blockers.map((item) => (
              <article key={item.title} className="border-t border-border pt-5">
                <h3 className="font-[family-name:var(--font-display)] text-lg font-semibold text-foreground">
                  {item.title}
                </h3>
                <p className="mt-2 text-sm leading-relaxed text-muted-foreground sm:text-base">
                  {item.detail}
                </p>
              </article>
            ))}
          </div>
        </div>
      </section>

      <section id="roadmap" className="border-t border-border">
        <div className="mx-auto max-w-6xl px-5 py-16 sm:px-8 sm:py-20">
          <Badge variant="secondary" className="mb-4">
            Roadmap
          </Badge>
          <h2 className="font-[family-name:var(--font-display)] text-3xl font-semibold tracking-tight sm:text-4xl">
            What an iOS fork can actually ship
          </h2>
          <p className="mt-4 max-w-2xl text-muted-foreground sm:text-lg">
            One job per phase. No fake “full Steam Deck on iPhone tomorrow”
            claims.
          </p>

          <ol className="mt-12 space-y-8">
            {phases.map((phase) => (
              <li
                key={phase.id}
                className="grid gap-3 border-l-2 border-steam/40 pl-5 sm:grid-cols-[7rem_1fr] sm:gap-8"
              >
                <div className="font-[family-name:var(--font-display)] text-sm font-semibold text-steam">
                  Phase {phase.id}
                </div>
                <div>
                  <div className="flex flex-wrap items-center gap-2">
                    <h3 className="font-[family-name:var(--font-display)] text-xl font-semibold">
                      {phase.title}
                    </h3>
                    <Badge variant="outline">{phase.status}</Badge>
                  </div>
                  <p className="mt-2 max-w-2xl text-muted-foreground">
                    {phase.summary}
                  </p>
                </div>
              </li>
            ))}
          </ol>
        </div>
      </section>

      <section id="build" className="border-t border-border bg-panel">
        <div className="mx-auto max-w-6xl px-5 py-16 sm:px-8 sm:py-20">
          <div className="flex items-center gap-3">
            <Smartphone className="size-5 text-steam" />
            <Badge variant="secondary">Mac required</Badge>
          </div>
          <h2 className="mt-4 font-[family-name:var(--font-display)] text-3xl font-semibold tracking-tight sm:text-4xl">
            Build the shell IPA
          </h2>
          <p className="mt-4 max-w-2xl text-muted-foreground sm:text-lg">
            This environment cannot run Xcode or sign an IPA. The{" "}
            <code className="text-steam">ios/DroidDeckIOS</code> SwiftUI app in
            this repo is what you open on a Mac.
          </p>

          <ol className="mt-10 grid gap-6 md:grid-cols-3">
            {buildSteps.map((step, index) => (
              <li key={step.title} className="border-t border-border pt-5">
                <p className="font-[family-name:var(--font-display)] text-sm font-semibold text-steam">
                  {index + 1}. {step.title}
                </p>
                <p className="mt-2 text-sm leading-relaxed text-muted-foreground sm:text-base">
                  {step.body}
                </p>
              </li>
            ))}
          </ol>

          <Accordion className="mt-12 max-w-3xl">
            <AccordionItem value="cli">
              <AccordionTrigger>xcodebuild export sketch</AccordionTrigger>
              <AccordionContent>
                <pre className="overflow-x-auto rounded-lg bg-background/80 p-4 text-xs text-muted-foreground sm:text-sm">
{`cd ios
# After opening once in Xcode to set signing:
xcodebuild -scheme DroidDeckIOS \\
  -configuration Release \\
  -archivePath build/DroidDeckIOS.xcarchive \\
  archive
xcodebuild -exportArchive \\
  -archivePath build/DroidDeckIOS.xcarchive \\
  -exportOptionsPlist ExportOptions.plist \\
  -exportPath build/ipa`}
                </pre>
              </AccordionContent>
            </AccordionItem>
            <AccordionItem value="license">
              <AccordionTrigger>License & upstream</AccordionTrigger>
              <AccordionContent>
                This fork starter is GPL-3.0, same as{" "}
                <a
                  className="text-steam underline-offset-2 hover:underline"
                  href={ANDROID_RELEASE.sourceUrl}
                  target="_blank"
                  rel="noreferrer"
                >
                  Droid-Deck/DroidDeck
                </a>
                . Steam and Proton remain Valve trademarks. Keep attribution,
                ship source with binaries, and do not claim official Apple App
                Store partnership.
              </AccordionContent>
            </AccordionItem>
          </Accordion>

          <div className="mt-10 flex flex-wrap gap-3">
            <a
              href={ANDROID_RELEASE.sourceUrl}
              target="_blank"
              rel="noreferrer"
              className={cn(buttonVariants({ size: "lg" }))}
            >
              <GitFork data-icon="inline-start" />
              Upstream Android source
            </a>
            <a
              href={ANDROID_RELEASE.apkUrl}
              target="_blank"
              rel="noreferrer"
              className={cn(buttonVariants({ size: "lg", variant: "outline" }))}
            >
              Download APK {ANDROID_RELEASE.version}
            </a>
          </div>
        </div>
      </section>

      <footer className="border-t border-border">
        <div className="mx-auto flex max-w-6xl flex-col gap-3 px-5 py-10 text-sm text-muted-foreground sm:flex-row sm:items-center sm:justify-between sm:px-8">
          <p>
            Community iOS fork starter · GPL-3.0 · Not affiliated with Valve or
            Apple
          </p>
          <p>
            Target Android release{" "}
            <a
              className="text-steam underline-offset-2 hover:underline"
              href={ANDROID_RELEASE.releaseUrl}
              target="_blank"
              rel="noreferrer"
            >
              {ANDROID_RELEASE.version}
            </a>
          </p>
        </div>
      </footer>
    </main>
  );
}
