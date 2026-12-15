from pathlib import Path
import shutil, subprocess, sys
checks = ['release','today','gold_prices','tooltips_search','auction_regressions','prices','layout','ui_recovery','themes','tales','roadmap','support','seller','first_launch','minimize','ui','ui2','theme_jester','whats_new','lootdex','package']
for check in checks:
    subprocess.run([sys.executable, f'work/test_{check}.py'], check=True)
chrome = shutil.which('google-chrome') or shutil.which('chromium') or shutil.which('chromium-browser')
if chrome and shutil.which('node') and subprocess.run(['node','-e','require("puppeteer-core")'], capture_output=True).returncode == 0:
    subprocess.run(['node', 'work/test_card_exporter.js'], check=True, env={**__import__('os').environ, 'CHROME': chrome})
    checks.append('card_exporter')
else:
    print('SKIP: card exporter browser check (needs Chrome and `npm i puppeteer-core`; run it before every release)')
print(f'PASS: all {len(checks)} release checks')
