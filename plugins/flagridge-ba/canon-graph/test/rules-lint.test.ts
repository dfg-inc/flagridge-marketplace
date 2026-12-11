import { mkdirSync, mkdtempSync, rmSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { afterEach, describe, expect, it } from 'vitest'
import { runCli } from '../src/cli'

const dirs: string[] = []
afterEach(() => {
  while (dirs.length) rmSync(dirs.pop()!, { recursive: true, force: true })
})

describe('flagridge-ba rules-lint', () => {
  it('fails, not passes, when the rules directory has no rules', async () => {
    const repo = mkdtempSync(join(tmpdir(), 'canon-rules-'))
    const empty = join(repo, 'no-rules')
    dirs.push(repo)
    mkdirSync(empty)
    const result = await runCli(['rules-lint', '--rules', empty], { repo })
    expect(result.code).not.toBe(0)
    expect(JSON.stringify(result.json)).toContain('no rule files found')
  })

  it('fails when the rules directory does not exist', async () => {
    const repo = mkdtempSync(join(tmpdir(), 'canon-rules-'))
    dirs.push(repo)
    const result = await runCli(['rules-lint', '--rules', join(repo, 'missing')], { repo })
    expect(result.code).not.toBe(0)
  })
})
