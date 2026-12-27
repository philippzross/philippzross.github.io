# AGENTS.md – personal website

## Project Overview

Guide for coding agents working in this repository. Read this before touching any files.

This is a personal website and blog built with Hugo.   
- **Live URL:** [www.philippzross.com](https://www.philippzross.com)  
- **Content directory:** `content/`  
- **Drafts directory:** `drafts/`  

### Website update protocol

1. When I manually edit content and ask you to update the website do the following:
    - Check my content for typos, grammatical errors, missing content, etc. and flag any issues I need to address before continuing
    - Once issues are addressed, run validation tests to ensure website builds properly
    - Assuming website builds appropriately, push changes to main via `git push origin main`
2. If I haven't made new manual edits and am asking you to test out new website designs or scripts for an analysis do the following:
    - Always start new work from an up-to-date main and checkout a new feature branch via:
    ```bash
    git checkout main
    git pull origin main
    git checkout -b <feature-branch>
    ``` 
    - Never push directly to `main`. Commit changes on your feature branch.
    - Push and open a Pull Request targeting `main` when ready for review, then I will manually merge the PR on GitHub.
3. Don't silently work around any problems you find. If you find a bug, open a GitHub issue in this repo and link it from the PR.

### Local Preview & Verification

- Preview locally:
  ```bash
  hugo server -D --bind 127.0.0.1 --port 1313 --baseURL http://localhost:1313/
  ```
- Verify the production build and internal links:
  ```bash
  python3 scripts/verify-site.py
  ```

### Writing & Content Guidelines

**When drafting or editing blog posts or other content:**

  - Make sure each piece of content in `content` includes:
  ```yaml
  ---
  title: "Post Title"
  date: "YYYY-MM-DD"
  description: "One-sentence summary for SEO and previews."
  tags: ["tag1", "tag2"]
  draft: true
  ---
  ```

  - **Images:** Store post images in `static/images/[post-slug]/` and always include descriptive `alt` text.

### Code & Design Rules

  - **Dependencies:** Do not install new npm packages without asking first.
