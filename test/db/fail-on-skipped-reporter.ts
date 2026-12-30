import type { Reporter, TestModule, Vitest } from "vitest/node";

/**
 * Fails the database run when a test was skipped. These suites skip
 * themselves when they can't see a database, so without this a broken
 * connection setup would look like a pass.
 */
export class FailOnSkippedReporter implements Reporter {
  private vitest: Vitest | undefined;

  onInit(vitest: Vitest): void {
    this.vitest = vitest;
  }

  onTestRunEnd(testModules: ReadonlyArray<TestModule>): void {
    // `-t <name>` skips everything that doesn't match, on purpose.
    if (this.vitest?.config.testNamePattern) return;

    const skipped = testModules.flatMap((testModule) =>
      [...testModule.children.allTests("skipped")].map(
        (test) => `${testModule.relativeModuleId} > ${test.fullName}`,
      ),
    );
    if (skipped.length === 0) return;

    console.error(`\n${skipped.length} database test(s) were skipped, which fails this run:`);
    for (const name of skipped) console.error(`  - ${name}`);
    process.exitCode = 1;
  }
}
