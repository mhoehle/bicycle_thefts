name: download-fahrraddiebstahl
on:
  schedule:
    - cron: "0 21 * * *"   # 22:00 Berlin in winter (CET = UTC+1)
    - cron: "0 20 * * *"   # 22:00 Berlin in summer (CEST = UTC+2)
  workflow_dispatch:        # lets you start it by hand for testing
permissions:
  contents: write
jobs:
  download:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
      - name: Download and commit
        run: |
          # GitHub cron is always UTC: skip the trigger that is wrong for the current season
          if [ "${{ github.event_name }}" = "schedule" ]; then
            offset=$(TZ=Europe/Berlin date +%z)
            if [ "$offset" = "+0100" ] && [ "${{ github.event.schedule }}" != "0 21 * * *" ]; then exit 0; fi
            if [ "$offset" = "+0200" ] && [ "${{ github.event.schedule }}" != "0 20 * * *" ]; then exit 0; fi
          fi

          mkdir -p data
          stamp=$(TZ=Europe/Berlin date +%Y-%m-%d_%H%M)
          file="data/Fahrraddiebstahl_${stamp}.csv"
          curl --fail --silent --show-error --location --retry 3 \
               -o "$file" "https://www.polizei-berlin.eu/Fahrraddiebstahl/Fahrraddiebstahl.csv"

          git config user.name "github-actions[bot]"
          git config user.email "github-actions[bot]@users.noreply.github.com"
          git add "$file"
          git commit -m "Fahrraddiebstahl download ${stamp}"
          git push
