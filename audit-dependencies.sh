#!/bin/bash

# Dependency Audit Script
# Automatically detects project type and runs appropriate audit tools

set -e

echo "=================================="
echo "Dependency Audit Script"
echo "=================================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

# Check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Node.js / JavaScript Project
audit_nodejs() {
    print_status "Detected Node.js project"
    echo ""

    if [ -f "package.json" ]; then
        # Determine package manager
        if [ -f "package-lock.json" ]; then
            PKG_MGR="npm"
        elif [ -f "yarn.lock" ]; then
            PKG_MGR="yarn"
        elif [ -f "pnpm-lock.yaml" ]; then
            PKG_MGR="pnpm"
        else
            PKG_MGR="npm"
        fi

        print_status "Using package manager: $PKG_MGR"
        echo ""

        # Check for outdated packages
        echo "📦 Checking for outdated packages..."
        echo "-----------------------------------"
        if [ "$PKG_MGR" = "npm" ]; then
            npm outdated || true
        elif [ "$PKG_MGR" = "yarn" ]; then
            yarn outdated || true
        elif [ "$PKG_MGR" = "pnpm" ]; then
            pnpm outdated || true
        fi
        echo ""

        # Security audit
        echo "🔒 Running security audit..."
        echo "-----------------------------------"
        if [ "$PKG_MGR" = "npm" ]; then
            npm audit || true
        elif [ "$PKG_MGR" = "yarn" ]; then
            yarn audit || true
        elif [ "$PKG_MGR" = "pnpm" ]; then
            pnpm audit || true
        fi
        echo ""

        # Check for unused dependencies
        if command_exists npx; then
            echo "🧹 Checking for unused dependencies..."
            echo "-----------------------------------"
            npx depcheck || true
            echo ""
        fi

        # Analyze bundle size if build directory exists
        if [ -d "build" ] || [ -d "dist" ]; then
            echo "📊 Analyzing bundle size..."
            echo "-----------------------------------"
            if command_exists du; then
                du -sh build/ 2>/dev/null || du -sh dist/ 2>/dev/null || true
            fi
            echo ""
        fi
    else
        print_error "package.json not found"
    fi
}

# Python Project
audit_python() {
    print_status "Detected Python project"
    echo ""

    # Check for outdated packages
    if command_exists pip; then
        echo "📦 Checking for outdated packages..."
        echo "-----------------------------------"
        pip list --outdated || true
        echo ""
    fi

    # Security audit
    if command_exists pip-audit; then
        echo "🔒 Running security audit (pip-audit)..."
        echo "-----------------------------------"
        pip-audit || true
        echo ""
    elif command_exists safety; then
        echo "🔒 Running security audit (safety)..."
        echo "-----------------------------------"
        safety check || true
        echo ""
    else
        print_warning "pip-audit or safety not installed. Install with: pip install pip-audit"
        echo ""
    fi

    # Show dependency tree
    if command_exists pipdeptree; then
        echo "🌳 Dependency tree..."
        echo "-----------------------------------"
        pipdeptree | head -50
        echo ""
    fi
}

# Ruby Project
audit_ruby() {
    print_status "Detected Ruby project"
    echo ""

    if [ -f "Gemfile" ]; then
        # Check for outdated packages
        if command_exists bundle; then
            echo "📦 Checking for outdated gems..."
            echo "-----------------------------------"
            bundle outdated || true
            echo ""

            # Security audit
            echo "🔒 Running security audit..."
            echo "-----------------------------------"
            bundle audit check --update || print_warning "bundle-audit not installed. Install with: gem install bundler-audit"
            echo ""
        fi
    else
        print_error "Gemfile not found"
    fi
}

# Java/Maven Project
audit_java_maven() {
    print_status "Detected Maven project"
    echo ""

    if command_exists mvn; then
        echo "📦 Checking for dependency updates..."
        echo "-----------------------------------"
        mvn versions:display-dependency-updates || true
        echo ""

        echo "📊 Dependency tree..."
        echo "-----------------------------------"
        mvn dependency:tree | head -100 || true
        echo ""

        echo "🔒 Running OWASP dependency check..."
        echo "-----------------------------------"
        print_warning "OWASP check can be slow. Uncomment if needed."
        # mvn org.owasp:dependency-check-maven:check || true
        echo ""
    else
        print_error "Maven not installed"
    fi
}

# Rust Project
audit_rust() {
    print_status "Detected Rust project"
    echo ""

    if command_exists cargo; then
        # Check for outdated packages
        if command_exists cargo-outdated; then
            echo "📦 Checking for outdated crates..."
            echo "-----------------------------------"
            cargo outdated || true
            echo ""
        else
            print_warning "cargo-outdated not installed. Install with: cargo install cargo-outdated"
            echo ""
        fi

        # Security audit
        if command_exists cargo-audit; then
            echo "🔒 Running security audit..."
            echo "-----------------------------------"
            cargo audit || true
            echo ""
        else
            print_warning "cargo-audit not installed. Install with: cargo install cargo-audit"
            echo ""
        fi

        # Dependency tree
        echo "🌳 Dependency tree..."
        echo "-----------------------------------"
        cargo tree --depth 3 || true
        echo ""
    else
        print_error "Cargo not installed"
    fi
}

# Go Project
audit_go() {
    print_status "Detected Go project"
    echo ""

    if command_exists go; then
        echo "📦 Checking for dependency updates..."
        echo "-----------------------------------"
        go list -u -m all || true
        echo ""

        # Security audit
        if command_exists govulncheck; then
            echo "🔒 Running vulnerability check..."
            echo "-----------------------------------"
            govulncheck ./... || true
            echo ""
        else
            print_warning "govulncheck not installed. Install with: go install golang.org/x/vuln/cmd/govulncheck@latest"
            echo ""
        fi
    else
        print_error "Go not installed"
    fi
}

# Detect project type and run appropriate audit
detect_and_audit() {
    local found=false

    # Check for Node.js
    if [ -f "package.json" ]; then
        audit_nodejs
        found=true
    fi

    # Check for Python
    if [ -f "requirements.txt" ] || [ -f "setup.py" ] || [ -f "pyproject.toml" ]; then
        audit_python
        found=true
    fi

    # Check for Ruby
    if [ -f "Gemfile" ]; then
        audit_ruby
        found=true
    fi

    # Check for Java/Maven
    if [ -f "pom.xml" ]; then
        audit_java_maven
        found=true
    fi

    # Check for Rust
    if [ -f "Cargo.toml" ]; then
        audit_rust
        found=true
    fi

    # Check for Go
    if [ -f "go.mod" ]; then
        audit_go
        found=true
    fi

    if [ "$found" = false ]; then
        print_error "No supported project files found"
        echo ""
        echo "Supported project types:"
        echo "  - Node.js (package.json)"
        echo "  - Python (requirements.txt, setup.py, pyproject.toml)"
        echo "  - Ruby (Gemfile)"
        echo "  - Java/Maven (pom.xml)"
        echo "  - Rust (Cargo.toml)"
        echo "  - Go (go.mod)"
        exit 1
    fi
}

# Main execution
main() {
    detect_and_audit

    echo ""
    echo "=================================="
    echo "Audit Complete!"
    echo "=================================="
    echo ""
    echo "📋 Review the findings above and take action on:"
    echo "   • High/Critical security vulnerabilities"
    echo "   • Severely outdated packages (>2 years)"
    echo "   • Unused dependencies"
    echo "   • Large package sizes"
    echo ""
    echo "See DEPENDENCY_AUDIT_GUIDE.md for detailed recommendations"
}

# Run main function
main
