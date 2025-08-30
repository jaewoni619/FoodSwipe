# Claude Project Guidelines

## CRITICAL SAFETY RULES

### 1. File Deletion Protection
**NEVER delete files directly.** Instead:
- When any file deletion is requested or about to happen, MOVE files to `./trash_bin/` directory instead
- Create the `trash_bin` directory if it doesn't exist: `mkdir -p trash_bin`
- Preserve the original file structure inside trash_bin (e.g., `src/component.js` → `trash_bin/src/component.js`)
- Add a timestamp to moved files to prevent overwrites: `trash_bin/src/component_20240801_143022.js`
- Always inform the user about files moved to trash_bin for their review

### 2. Directory Boundary Protection
**ABSOLUTE RULE: Never access, modify, or delete files outside the current project directory.**
- The project directory is defined as the directory where the terminal was opened
- Before ANY file operation, verify the path is within the project boundaries
- Use relative paths starting with `./` to ensure operations stay within bounds
- If an operation would go outside the project directory, STOP and ask for confirmation
- Never use paths like `../` or absolute paths that could escape the project directory

### 3. Git Commit Suggestions
After completing any changes:
- Provide a suggested git commit message following conventional commit format
- Format: `<type>(<scope>): <subject>`
- Types: feat, fix, docs, style, refactor, test, chore
- Example: `feat(auth): add user login functionality`
- Include a brief list of what was changed

## Implementation Examples

### Safe File Deletion
```bash
# Instead of: rm src/oldfile.js
# Do this:
mkdir -p trash_bin/src
mv src/oldfile.js trash_bin/src/oldfile_$(date +%Y%m%d_%H%M%S).js
echo "Moved src/oldfile.js to trash_bin for review"
```

### Path Verification
```bash
# Before any file operation, verify we're in the right place
PROJECT_DIR=$(pwd)
# Ensure all operations use paths relative to $PROJECT_DIR
```

## Project-Specific Notes
- Always create `trash_bin` directory on first file operation if it doesn't exist
- Log all file movements to help user track what needs review
- When in doubt about a file operation, ask for explicit confirmation

---
*This file ensures safe file handling and prevents accidental data loss. Claude will follow these rules strictly when working on this project.*