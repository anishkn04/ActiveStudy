import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["menu", "desktopDropdown", "mobileDropdown", "mobileMenu"]

    connect() {
        this.closeOnClickOutside = this.closeOnClickOutside.bind(this)
        document.addEventListener("click", this.closeOnClickOutside)
    }

    disconnect() {
        document.removeEventListener("click", this.closeOnClickOutside)
    }

    toggleDesktopDropdown(event) {
        event.stopPropagation()
        this.desktopDropdownTarget.classList.toggle("hidden")
    }

    toggleMobileDropdown(event) {
        event.stopPropagation()
        this.mobileDropdownTarget.classList.toggle("hidden")
    }

    toggleMobileMenu(event) {
        event.stopPropagation()
        this.mobileMenuTarget.classList.toggle("hidden")
    }

    closeDesktopDropdown(event) {
        event.stopPropagation()
        if (this.hasDesktopDropdownTarget) {
            this.desktopDropdownTarget.classList.add("hidden")
        }
    }

    closeMobileDropdown(event) {
        event.stopPropagation()
        if (this.hasMobileDropdownTarget) {
            this.mobileDropdownTarget.classList.add("hidden")
        }
    }

    closeMobileMenu(event) {
        event.stopPropagation()
        if (this.hasMobileMenuTarget) {
            this.mobileMenuTarget.classList.add("hidden")
        }
    }

    closeOnClickOutside(event) {
        if (!this.element.contains(event.target)) {
            if (this.hasDesktopDropdownTarget) {
                this.desktopDropdownTarget.classList.add("hidden")
            }
            if (this.hasMobileDropdownTarget) {
                this.mobileDropdownTarget.classList.add("hidden")
            }
            if (this.hasMobileMenuTarget) {
                this.mobileMenuTarget.classList.add("hidden")
            }
        }
    }
}
