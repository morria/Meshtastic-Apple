#!/bin/bash

# Meshtastic Swift Package Manager Build Script
# This script provides convenient build commands for the SPM-based project

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to show usage
show_usage() {
    cat << EOF
Meshtastic Build Script

Usage: ./build.sh [command] [options]

Commands:
    build               Build all SPM modules (debug)
    release             Build all SPM modules (release)
    test                Run all tests
    clean               Clean build artifacts
    resolve             Resolve package dependencies
    update              Update package dependencies
    xcode               Build iOS app with xcodebuild
    all                 Clean, resolve, build, and test
    help                Show this help message

Options:
    --verbose           Show detailed build output

Examples:
    ./build.sh build
    ./build.sh release
    ./build.sh test
    ./build.sh xcode
    ./build.sh all

EOF
}

# Check if swift is available
check_swift() {
    if ! command -v swift &> /dev/null; then
        print_error "Swift is not installed or not in PATH"
        print_info "Install Xcode Command Line Tools: xcode-select --install"
        exit 1
    fi
    print_info "Using Swift $(swift --version | head -1)"
}

# Build function
build_spm() {
    local config=$1
    print_info "Building SPM modules ($config)..."

    if [ "$VERBOSE" = true ]; then
        swift build -c "$config"
    else
        swift build -c "$config" 2>&1 | grep -E "error:|warning:|Compiling|Linking" || true
    fi

    if [ $? -eq 0 ]; then
        print_success "Build completed successfully"
    else
        print_error "Build failed"
        exit 1
    fi
}

# Test function
run_tests() {
    print_info "Running tests..."

    if [ "$VERBOSE" = true ]; then
        swift test
    else
        swift test 2>&1 | grep -E "error:|warning:|Test|Executed" || true
    fi

    if [ $? -eq 0 ]; then
        print_success "Tests passed"
    else
        print_error "Tests failed"
        exit 1
    fi
}

# Clean function
clean_build() {
    print_info "Cleaning build artifacts..."
    swift package clean
    print_success "Clean completed"
}

# Resolve dependencies
resolve_deps() {
    print_info "Resolving package dependencies..."
    swift package resolve
    print_success "Dependencies resolved"
}

# Update dependencies
update_deps() {
    print_info "Updating package dependencies..."
    swift package update
    print_success "Dependencies updated"
}

# Build with xcodebuild
build_xcode() {
    print_info "Building iOS app with xcodebuild..."

    if ! command -v xcodebuild &> /dev/null; then
        print_error "xcodebuild is not available"
        exit 1
    fi

    xcodebuild -scheme Meshtastic \
               -destination 'platform=iOS Simulator,name=iPhone 15' \
               -configuration Debug \
               build

    if [ $? -eq 0 ]; then
        print_success "Xcode build completed"
    else
        print_error "Xcode build failed"
        exit 1
    fi
}

# Build all
build_all() {
    clean_build
    resolve_deps
    build_spm "debug"
    run_tests
}

# Parse arguments
VERBOSE=false
COMMAND=""

while [[ $# -gt 0 ]]; do
    case $1 in
        --verbose)
            VERBOSE=true
            shift
            ;;
        help|--help|-h)
            show_usage
            exit 0
            ;;
        build|release|test|clean|resolve|update|xcode|all)
            COMMAND=$1
            shift
            ;;
        *)
            print_error "Unknown option: $1"
            show_usage
            exit 1
            ;;
    esac
done

# Default to build if no command specified
if [ -z "$COMMAND" ]; then
    COMMAND="build"
fi

# Execute command
check_swift

case $COMMAND in
    build)
        build_spm "debug"
        ;;
    release)
        build_spm "release"
        ;;
    test)
        run_tests
        ;;
    clean)
        clean_build
        ;;
    resolve)
        resolve_deps
        ;;
    update)
        update_deps
        ;;
    xcode)
        build_xcode
        ;;
    all)
        build_all
        ;;
esac

print_success "Done!"
