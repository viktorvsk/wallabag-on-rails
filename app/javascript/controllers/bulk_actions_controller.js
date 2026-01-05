import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["selectAll", "count", "actions", "entryIds", "removeEntryIds"]

  connect() {
    this.updateUI()
    document.addEventListener("change", this.handleCheckboxChange.bind(this))
  }

  disconnect() {
    document.removeEventListener("change", this.handleCheckboxChange.bind(this))
  }

  handleCheckboxChange(event) {
    if (event.target.matches('[data-bulk-checkbox]')) {
      this.updateUI()
    }
  }

  toggleAll(event) {
    const checkboxes = document.querySelectorAll('[data-bulk-checkbox]')
    const checked = event.currentTarget.checked
    checkboxes.forEach(checkbox => {
      checkbox.checked = checked
    })
    this.updateUI()
  }

  updateUI() {
    const checkboxes = document.querySelectorAll('[data-bulk-checkbox]:checked')
    const count = checkboxes.length
    const entryIds = Array.from(checkboxes).map(cb => cb.value).filter(id => id)

    if (this.countTarget) {
      this.countTarget.textContent = `${count} selected`
    }
    
    if (this.entryIdsTarget) {
      this.entryIdsTarget.value = entryIds.join(",")
    }
    
    if (this.removeEntryIdsTarget) {
      this.removeEntryIdsTarget.value = entryIds.join(",")
    }

    if (this.actionsTarget) {
      if (count > 0) {
        this.actionsTarget.classList.remove("hidden")
      } else {
        this.actionsTarget.classList.add("hidden")
      }
    }

    if (this.selectAllTarget) {
      const allCheckboxes = document.querySelectorAll('[data-bulk-checkbox]')
      this.selectAllTarget.checked = allCheckboxes.length > 0 && checkboxes.length === allCheckboxes.length
    }
  }
}
