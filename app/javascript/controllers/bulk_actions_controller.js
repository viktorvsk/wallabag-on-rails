import { Controller } from "@hotwired/stimulus"


export default class extends Controller {
  static targets = [
    "selectAll", "count", "actions", "entryIds", "removeEntryIds",
    "selectAllBanner", "selectAllMessage", "selectAllMatchingInput"
  ]
  static values = {
    total: Number,
    count: Number
  }

  connect() {
    this.allMatchingSelected = false
    this.updateUI()
    document.addEventListener("change", this.handleCheckboxChange.bind(this))
  }

  disconnect() {
    document.removeEventListener("change", this.handleCheckboxChange.bind(this))
  }

  handleCheckboxChange(event) {
    if (event.target.matches('[data-bulk-checkbox]')) {
      this.allMatchingSelected = false
      this.updateUI()
    }
  }

  toggleAll(event) {
    const checkboxes = document.querySelectorAll('[data-bulk-checkbox]')
    const checked = event.currentTarget.checked
    checkboxes.forEach(checkbox => {
      checkbox.checked = checked
    })

    if (!checked) {
      this.allMatchingSelected = false
    }

    this.updateUI()
  }

  selectAllMatching(event) {
    event.preventDefault()
    this.allMatchingSelected = true
    this.updateUI()
  }

  clearSelection() {
    this.allMatchingSelected = false
    const checkboxes = document.querySelectorAll('[data-bulk-checkbox]')
    checkboxes.forEach(cb => cb.checked = false)
    if (this.selectAllTarget) this.selectAllTarget.checked = false
    this.updateUI()
  }

  updateUI() {
    const checkboxes = document.querySelectorAll('[data-bulk-checkbox]:checked')
    const count = checkboxes.length
    const entryIds = Array.from(checkboxes).map(cb => cb.value).filter(id => id)

    // Update Hidden Inputs
    if (this.entryIdsTarget) this.entryIdsTarget.value = entryIds.join(",")
    if (this.removeEntryIdsTarget) this.removeEntryIdsTarget.value = entryIds.join(",")

    if (this.hasSelectAllMatchingInputTarget) {
      this.selectAllMatchingInputTargets.forEach(input => {
        input.value = this.allMatchingSelected ? "true" : "false"
      })
    }

    // Update Actions Visibility - Force remove hidden class if items selected
    if (this.hasActionsTarget) {
      if (count > 0 || this.allMatchingSelected) {
        this.actionsTarget.classList.remove("hidden")
        this.actionsTarget.style.display = "flex" // Ensure it's visible
      } else {
        this.actionsTarget.classList.add("hidden")
        this.actionsTarget.style.display = "none"
      }
    }

    // Update Count Text
    if (this.countTarget) {
      if (this.allMatchingSelected) {
        this.countTarget.textContent = `${this.totalValue} selected`
      } else {
        this.countTarget.textContent = `${count} selected`
      }
    }

    // Update Banner
    if (this.hasSelectAllBannerTarget) {
      if (this.allMatchingSelected) {
        this.selectAllBannerTarget.innerHTML = `
          All <span class="font-bold">${this.totalValue}</span> entries are selected.
          <button type="button" data-action="click->bulk-actions#clearSelection" class="underline hover:text-blue-900 ml-1">
            Clear selection
          </button>
        `
        this.selectAllBannerTarget.classList.remove("hidden")
      } else if (this.selectAllTarget && this.selectAllTarget.checked && this.totalValue > this.countValue) {
        this.selectAllBannerTarget.innerHTML = `
          All <span class="font-bold">${this.countValue}</span> entries on this page are selected.
          <button type="button" data-action="click->bulk-actions#selectAllMatching" class="underline font-bold hover:text-blue-900 ml-1">
            Select all ${this.totalValue} entries matching this filter
          </button>
        `
        this.selectAllBannerTarget.classList.remove("hidden")
      } else {
        this.selectAllBannerTarget.classList.add("hidden")
      }
    }

    // Update Actions Visibility
    if (this.actionsTarget) {
      if (count > 0 || this.allMatchingSelected) {
        this.actionsTarget.classList.remove("hidden")
      } else {
        this.actionsTarget.classList.add("hidden")
      }
    }

    // Update Select All Checkbox State
    if (this.selectAllTarget) {
      const allCheckboxes = document.querySelectorAll('[data-bulk-checkbox]')
      const allChecked = allCheckboxes.length > 0 && checkboxes.length === allCheckboxes.length
      this.selectAllTarget.checked = allChecked
      // Partially checked state?
      this.selectAllTarget.indeterminate = count > 0 && !allChecked
    }
  }
}
