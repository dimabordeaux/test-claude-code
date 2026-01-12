# Dependency Audit Guide

## Overview
This guide provides a framework for auditing dependencies across different project types to identify outdated packages, security vulnerabilities, and unnecessary bloat.

---

## For Node.js/JavaScript Projects

### Tools & Commands

#### Check for Outdated Packages
```bash
npm outdated
# or with yarn
yarn outdated
# or with pnpm
pnpm outdated
```

#### Security Vulnerability Scanning
```bash
npm audit
npm audit fix  # Auto-fix vulnerabilities
npm audit fix --force  # Fix including breaking changes

# Using dedicated tools
npx snyk test
npx npm-check-updates -u  # Interactive update
```

#### Analyze Bundle Size
```bash
npx webpack-bundle-analyzer
npx source-map-explorer build/static/js/*.js
npm install -g cost-of-modules && cost-of-modules
```

### Best Practices
- Keep dependencies updated regularly (at least monthly)
- Use `^` (caret) for minor updates, `~` (tilde) for patch updates
- Lock versions with package-lock.json or yarn.lock
- Separate devDependencies from dependencies
- Remove unused packages: `npm prune` or `npx depcheck`
- Consider alternatives for heavy packages

### Red Flags
- Packages with no updates in 2+ years
- High/Critical severity vulnerabilities
- Duplicate dependencies at different versions
- Large packages (>1MB) for simple functionality
- Deep dependency trees (transitive dependencies)

---

## For Python Projects

### Tools & Commands

#### Check for Outdated Packages
```bash
pip list --outdated
pip-review --local --interactive  # Install: pip install pip-review
poetry show --outdated  # If using Poetry
```

#### Security Vulnerability Scanning
```bash
pip-audit  # Install: pip install pip-audit
safety check  # Install: pip install safety
bandit -r .  # Static security analysis
```

#### Analyze Dependencies
```bash
pipdeptree  # Visualize dependency tree
pip install pip-licenses && pip-licenses  # Check licenses
```

### Best Practices
- Use virtual environments (venv, virtualenv, conda)
- Pin exact versions in production: requirements.txt
- Use requirements-dev.txt for development dependencies
- Consider using Poetry or Pipenv for dependency management
- Regular updates: `pip install --upgrade package-name`

### Red Flags
- Unmaintained packages (no PyPI updates in 2+ years)
- Known CVEs in dependencies
- Conflicting version requirements
- Unnecessary system-level packages
- Packages with native C extensions (unless required)

---

## For Java/Maven Projects

### Tools & Commands

#### Check for Outdated Packages
```bash
mvn versions:display-dependency-updates
mvn versions:display-plugin-updates
```

#### Security Vulnerability Scanning
```bash
mvn dependency:tree  # Analyze dependency tree
mvn org.owasp:dependency-check-maven:check  # OWASP check
```

### Best Practices
- Use dependency management in parent POM
- Exclude transitive dependencies when not needed
- Regular updates of maven plugins
- Use Maven Enforcer Plugin for version conflicts
- Define dependency versions in properties

---

## For Ruby Projects

### Tools & Commands

#### Check for Outdated Packages
```bash
bundle outdated
gem outdated
```

#### Security Vulnerability Scanning
```bash
bundle audit check --update
brakeman -A  # For Rails applications
```

---

## For Rust Projects

### Tools & Commands

#### Check for Outdated Packages
```bash
cargo outdated
cargo tree  # Dependency tree
```

#### Security Vulnerability Scanning
```bash
cargo audit
cargo deny check
```

---

## For Go Projects

### Tools & Commands

#### Check for Outdated Packages
```bash
go list -u -m all
go get -u ./...  # Update all
```

#### Security Vulnerability Scanning
```bash
govulncheck ./...
go list -json -m all | nancy sleuth
```

---

## General Dependency Management Principles

### 1. **Regular Audits**
- Weekly: Security vulnerability scans
- Monthly: Check for outdated packages
- Quarterly: Deep dependency analysis and cleanup

### 2. **Update Strategy**
- **Patch updates (x.y.Z)**: Apply immediately
- **Minor updates (x.Y.z)**: Review changelog, test, then apply
- **Major updates (X.y.z)**: Thorough testing, budget time for refactoring

### 3. **Security First**
- Never ignore high/critical vulnerabilities
- Subscribe to security advisories for your dependencies
- Use automated tools like Dependabot, Renovate, or Snyk
- Implement CI/CD security checks

### 4. **Minimize Bloat**
- Ask: "Do I really need this dependency?"
- Consider implementing simple functionality yourself
- Use lighter alternatives when available
- Tree-shake and remove unused code
- Monitor bundle/build sizes

### 5. **License Compliance**
- Document all dependency licenses
- Ensure compatibility with your project license
- Watch for copyleft licenses (GPL, AGPL) in commercial projects

### 6. **Dependency Health Indicators**
- Active maintenance (recent commits)
- Good documentation
- Responsive to issues
- Regular releases
- Large community/adoption
- Few open critical issues

---

## Common Bloat Patterns to Avoid

### 1. **Utility Libraries for Simple Tasks**
```javascript
// BAD: Adding lodash just for one function
import _ from 'lodash'
_.isArray(x)

// GOOD: Use native JavaScript
Array.isArray(x)
```

### 2. **Moment.js (Huge Size)**
```javascript
// BAD: 289KB moment.js
import moment from 'moment'

// GOOD: 7KB date-fns or native Intl API
import { format } from 'date-fns'
```

### 3. **Entire Framework for Small Feature**
- Don't import jQuery just for AJAX (use fetch)
- Don't import entire UI library for one component
- Don't use Electron for simple scripts (use native)

### 4. **Duplicate Functionality**
- Using both axios and node-fetch
- Multiple date libraries
- Multiple testing frameworks
- Multiple state management solutions

---

## Automated Tools Setup

### GitHub Dependabot
```yaml
# .github/dependabot.yml
version: 2
updates:
  - package-ecosystem: "npm"
    directory: "/"
    schedule:
      interval: "weekly"
    open-pull-requests-limit: 10
```

### Renovate Bot
```json
{
  "extends": ["config:base"],
  "schedule": ["before 3am on Monday"],
  "packageRules": [
    {
      "updateTypes": ["minor", "patch"],
      "automerge": true
    }
  ]
}
```

### Snyk Integration
```yaml
# .snyk file
version: v1.22.0
ignore: {}
patch: {}
```

---

## Action Items for New Projects

### Initial Setup Checklist
- [ ] Choose dependency management tool
- [ ] Set up lock files
- [ ] Configure security scanning in CI/CD
- [ ] Set up automated dependency updates (Dependabot/Renovate)
- [ ] Document dependency update policy
- [ ] Create DEPENDENCIES.md listing critical dependencies
- [ ] Set up pre-commit hooks for dependency checks
- [ ] Configure bundle size monitoring
- [ ] Review and document license compatibility

### Ongoing Maintenance Checklist
- [ ] Run security audit (weekly)
- [ ] Check for outdated packages (monthly)
- [ ] Review and update dependencies (monthly)
- [ ] Analyze bundle/build size (monthly)
- [ ] Audit transitive dependencies (quarterly)
- [ ] Remove unused dependencies (quarterly)
- [ ] Review license compliance (quarterly)

---

## Example Dependency Audit Report Template

```markdown
# Dependency Audit Report
**Date:** YYYY-MM-DD
**Auditor:** [Name]

## Summary
- Total Dependencies: X
- Outdated: Y
- Vulnerabilities: Z (High: A, Medium: B, Low: C)
- Bloat Detected: N packages

## Security Vulnerabilities
| Package | Severity | CVE | Fix Available | Action |
|---------|----------|-----|---------------|--------|
| example | High     | CVE-2023-XXXX | Yes (v2.0.1) | Update immediately |

## Outdated Packages
| Package | Current | Latest | Type | Priority |
|---------|---------|--------|------|----------|
| example | 1.0.0   | 2.5.0  | Major | High |

## Bloat Analysis
| Package | Size | Usage | Recommendation |
|---------|------|-------|----------------|
| example | 2.5MB | Minimal | Replace with lighter alternative |

## Recommendations
1. [Immediate action items]
2. [Short-term improvements]
3. [Long-term strategic changes]

## Next Review Date
[Date for next audit]
```

---

## Resources

### Security Advisory Sources
- npm: https://github.com/advisories
- PyPI: https://pypi.org/project/safety/
- RubySec: https://rubysec.com/
- Go: https://pkg.go.dev/vuln/
- NIST NVD: https://nvd.nist.gov/

### Helpful Tools
- **Snyk**: https://snyk.io/
- **Dependabot**: Built into GitHub
- **Renovate**: https://renovatebot.com/
- **Socket.dev**: Supply chain security
- **OWASP Dependency-Check**: https://owasp.org/www-project-dependency-check/

---

*This guide should be customized based on your specific project needs and organizational policies.*
