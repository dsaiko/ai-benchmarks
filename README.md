# AI Models Coding Benchmarks

🇬🇧 **English** · 🇨🇿 **[Česky](#česky)**

The public standings page of the **[fixpoint](https://github.com/dsaiko/fixpoint)**
reviewer bench: how well AI models find planted defects in the same link-shortener
service written in seven languages, plus a design document. Bilingual (CS/EN),
one self-contained page, built with [Astro](https://astro.build).

Live: **[www.saiko.cz/ai-benchmarks](https://www.saiko.cz/ai-benchmarks/)**

## Where the numbers come from

Nothing numeric is typed into this repository. The page is rendered from
`src/data/results.json`, a verbatim copy of fixpoint's `bench/results.json`,
which fixpoint's `make bench-readme` writes from `bench/results.csv` together
with its README table and `bench/report.html`. The methodology, the per-run
seed tables and the raw CSV live in the fixpoint repository; this site only
renders them.

## Updating the table

After a new bench run, from the fixpoint checkout:

```bash
make bench-publish      # bench-readme, then `make publish` here
```

or from this repository:

```bash
make update             # copy results.json from FIXPOINT_DIR, or fetch it from GitHub
make deploy             # build + sync to S3 + CloudFront invalidation
make publish            # both
```

Commit `src/data/results.json` with the deploy: its diff is the changelog of
the standings.

## Local development

```bash
make setup      # npm install
make dev        # astro dev
make preview    # build + serve dist/ locally
```

Copy `Makefile.local.example` → `Makefile.local` for the deploy settings. The
page is synced to `s3://www.saiko.cz/ai-benchmarks/` and only `/ai-benchmarks/*`
is invalidated, like the other projects on www.saiko.cz.

## License

MIT © Dušan Saiko — part of [saiko.cz](https://www.saiko.cz).

---

<a id="česky"></a>

## Česky

Veřejná stránka s pořadím z benchmarku revizorů nástroje
**[fixpoint](https://github.com/dsaiko/fixpoint)**: jak dobře AI modely hledají
nastražené chyby ve stejné službě (zkracovač odkazů) napsané v sedmi jazycích,
plus v návrhovém dokumentu. Dvojjazyčná (CS/EN), jedna soběstačná stránka,
postavená v [Astru](https://astro.build).

Naživo: **[www.saiko.cz/ai-benchmarks](https://www.saiko.cz/ai-benchmarks/)**

### Odkud jsou čísla

Do tohoto repozitáře se žádné číslo nepíše ručně. Stránka se generuje ze
`src/data/results.json`, doslovné kopie fixpointího `bench/results.json`, které
zapisuje `make bench-readme` z `bench/results.csv` spolu s tabulkou v README
a `bench/report.html`. Metodika, tabulky po bězích i surové CSV žijí
v repozitáři fixpointu; tento web je jen vykresluje.

### Aktualizace tabulky

Po novém běhu benchmarku, z checkoutu fixpointu:

```bash
make bench-publish      # bench-readme a pak `make publish` tady
```

nebo z tohoto repozitáře:

```bash
make update             # zkopíruje results.json z FIXPOINT_DIR, nebo ho stáhne z GitHubu
make deploy             # build + sync na S3 + invalidace CloudFrontu
make publish            # obojí
```

`src/data/results.json` commitujte spolu s nasazením: jeho diff je changelog
pořadí.
