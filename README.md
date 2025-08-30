# Adepthood Scaffold Script

This script generates folder and file structures in an Obsidian vault to support the **APTITUDE** program.

## Usage

```bash
# Generate the full 10-stage APTITUDE scaffold
bash adepthood_scaffold.sh /path/to/vault YYYY-MM-DD

# Generate a 5-week RETURN scaffold (pause period with Metta)
bash adepthood_scaffold.sh /path/to/vault YYYY-MM-DD return
```

- `YYYY-MM-DD` is the start date of the cycle.
- Daily journals are named `YYYY-MM-DD-##.md`.
- Weekly recaps are named `YYYY-MM-DD-w#.md`.
- Stage recaps are `YYYY-MM-DD-s.md`.
- Return recaps are `YYYY-MM-DD-r.md`.

## Notes

- Journals increment every day (including on weeks with recaps).
- ULTRAVIOLET and CLEAR LIGHT are 42 days each; all others are 21 days.
- Running the script again with a new date simply adds a new dated folder under each stage or RETURN.
