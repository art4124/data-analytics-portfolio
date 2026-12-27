# Data Analytics Portfolio

A responsive portfolio site for work in healthcare, people/workforce, and behavioral analytics, with an emphasis on communication, research interests, and a growing analytics skill set.

**Website:** https://art4124.github.io/data-analytics-portfolio/

> **Project status:** Projects 01 (Patient Access & Healthcare Operations) and 02 (Employee Attrition & Workforce Analytics) are completed. Other listed projects remain planned; their previews are illustrative only.

## What's included

- Responsive portfolio with single-selection healthcare, workforce, and behavioral filters on the Projects page.
- Project-planning pages outlining potential questions, datasets, and intended deliverables.
- About, experience, and contact pages.
- English, Spanish, and Korean interface translations.
- HTML/CSS/JavaScript styling and interactions, published through GitHub Pages.

## Case-study areas

| Case study | Current status |
| --- | --- |
| Patient access and appointment no-shows | [Completed: case study, data, code and Tableau dashboard](https://art4124.github.io/data-analytics-portfolio/patient-access.html) |
| Employee attrition and workforce analytics | [Completed: case study, data, code and Tableau dashboard](https://art4124.github.io/data-analytics-portfolio/employee-attrition.html) |
| Behavioral and mental well-being analysis | Planned |
| Student engagement and academic outcomes | Planned |

See [the Projects page](https://art4124.github.io/data-analytics-portfolio/projects.html) for each project's intended approach. The repository should not be interpreted as evidence that all analyses, dashboards, or certifications have already been completed.

## Repository guide

| Files | Purpose |
| --- | --- |
| `index.html`, `projects.html` | Main landing and project overview |
| `project-filters.js` | Animated single-selection project filters |\n| `healthcare.html`, `workforce.html`, `behavioral.html` | Redirects for older category links |
| `about.html`, `contact.html` | Background and contact |
| `styles.css`, `nav.css`, `footer.css` | Shared styling |
| `about.css`, `contact.css`, `category.css`, `hero-fix.css` | Page-specific styling |
| `language.js` and other `*-language.js` scripts | Localized UI text |
| `experience-carousel.js`, `about-title-fix.js` | About-page interactions and refinements |
| `hero.png`, `hero.svg`, `icon.WEBP`, `me.JPEG` | Site assets |

Files are kept at their current paths to preserve existing relative imports and deployed pages.

## Run locally

This is a static site with no package installation or build step.

```sh
python3 -m http.server 8000
```

Then open http://localhost:8000/ in a browser. You can also inspect the individual HTML pages directly.

## My contribution and tools

I directed the project scope, organization, content priorities, responsive design decisions, multilingual presentation, testing, and iterative revisions, using AI as a coding and debugging collaborator. Technologies represented in the site include HTML, CSS, JavaScript, and GitHub Pages. These website-development activities are distinct from professional data-analysis experience.

## Next steps

- Continue publishing reproducible case studies with source data, methods, visualizations, and findings.
- Replace the remaining planned-project preview figures when those studies are complete.
- Add repeatable checks for navigation, translations, and mobile usability.

**Data and privacy:** Future case studies should use appropriately licensed public, synthetic, or de-identified data—not private patient or employee records. Public source visibility does not imply an open-source reuse license.
