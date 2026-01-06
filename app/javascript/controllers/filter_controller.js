import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "form", "tagsInput", "tagsExcludeInput", "page",
    "content", "toggleIcon",
    "domainInput", "domainHidden", "domainList", "domainTags", "domainOption",
    "minTime", "maxTime",
  ]
  static values = { debounceDelay: Number }

  connect() {
    this.debounceDelayValue = this.debounceDelayValue || 500
    this.searchTimeout = null
    this.restoreVisibility()
  }

  // --- Visibility ---

  toggleVisibility() {
    this.contentTarget.classList.toggle("hidden")
    const isHidden = this.contentTarget.classList.contains("hidden")
    localStorage.setItem("filters_visible", !isHidden)
    this.updateToggleIcon(isHidden)
  }

  restoreVisibility() {
    const isVisible = localStorage.getItem("filters_visible") === "true"
    if (isVisible) {
      this.contentTarget.classList.remove("hidden")
    } else {
      this.contentTarget.classList.add("hidden")
    }
    this.updateToggleIcon(!isVisible)
  }

  updateToggleIcon(isHidden) {
    if (this.hasToggleIconTarget) {
      this.toggleIconTarget.style.transform = isHidden ? "rotate(0deg)" : "rotate(180deg)"
    }
  }

  // --- Utils ---

  stopPropagation(event) {
    event.stopPropagation()
  }

  // --- General ---

  clear(event) {
    if (event) event.stopPropagation()
    const form = this.formTarget
    const inputs = form.querySelectorAll("input, select")
    inputs.forEach(input => {
      if (input.type !== "hidden" && input.name !== "page" && input.name !== "commit") {
        if (input.type === "checkbox" || input.type === "radio") {
          input.checked = false
        } else {
          input.value = ""
        }
      }
    })

    // Clear custom domain tags
    if (this.hasDomainHiddenTarget) this.domainHiddenTarget.value = ""
    if (this.hasDomainTagsTarget) this.domainTagsTarget.innerHTML = ""


    this.pageTarget.value = 1
    this.submitForm()
  }

  updateStatus(event) {
    this.pageTarget.value = 1
    this.submitForm()
  }

  updateSort(event) {
    this.pageTarget.value = 1
    this.submitForm()
  }

  debouncedSearch(event) {
    this.pageTarget.value = 1
    clearTimeout(this.searchTimeout)
    this.searchTimeout = setTimeout(() => {
      this.submitForm()
    }, this.debounceDelayValue)
  }

  debouncedSubmit() {
    clearTimeout(this.searchTimeout)
    this.searchTimeout = setTimeout(() => {
      this.submitForm()
    }, this.debounceDelayValue)
  }

  submitForm() {
    this.formTarget.requestSubmit()
  }

  // --- Tags ---

  updateTags(event) {
    this.pageTarget.value = 1
    this.debouncedSubmit()
  }

  updateExcludeTags(event) {
    this.pageTarget.value = 1
    this.debouncedSubmit()
  }

  toggleTag(event) {
    this.toggleTagLogic(event, this.tagsInputTarget)
  }

  toggleExcludeTag(event) {
    this.toggleTagLogic(event, this.tagsExcludeInputTarget)
  }

  toggleTagLogic(event, inputTarget) {
    const tag = event.currentTarget.dataset.tag
    const currentTags = inputTarget.value.split(",").map(t => t.trim()).filter(t => t.length > 0)

    if (currentTags.includes(tag)) {
      const newTags = currentTags.filter(t => t !== tag)
      inputTarget.value = newTags.join(", ")
    } else {
      currentTags.push(tag)
      inputTarget.value = currentTags.join(", ")
    }

    this.pageTarget.value = 1
    this.submitForm()
  }

  // --- Domains Typeahead ---

  showAllDomains(event) {
    if (event.target.value.trim() === "") {
      this.domainOptionTargets.forEach(option => option.classList.remove("hidden"))
      this.domainListTarget.classList.remove("hidden")
    }
  }

  filterDomains(event) {
    const query = event.target.value.toLowerCase()

    this.domainOptionTargets.forEach(option => {
      const value = option.dataset.value.toLowerCase()
      if (value.includes(query)) {
        option.classList.remove("hidden")
      } else {
        option.classList.add("hidden")
      }
    })

    this.domainListTarget.classList.remove("hidden")
  }

  selectDomain(event) {
    const domain = event.currentTarget.dataset.value
    this.addDomainTag(domain)
    this.domainInputTarget.value = ""
    this.domainListTarget.classList.add("hidden")

    this.pageTarget.value = 1
    this.submitForm()
  }

  removeDomain(event) {
    const domain = event.currentTarget.dataset.value
    const currentDomains = this.domainHiddenTarget.value.split(",").map(d => d.trim()).filter(d => d.length > 0)
    const newDomains = currentDomains.filter(d => d !== domain)
    this.domainHiddenTarget.value = newDomains.join(",")
    event.currentTarget.remove()

    this.pageTarget.value = 1
    this.submitForm()
  }

  addDomainTag(domain) {
    const currentDomains = this.domainHiddenTarget.value.split(",").map(d => d.trim()).filter(d => d.length > 0)
    if (currentDomains.includes(domain)) return

    currentDomains.push(domain)
    this.domainHiddenTarget.value = currentDomains.join(",")

    const tag = document.createElement("button")
    tag.type = "button"
    tag.className = "inline-flex items-center gap-1 px-2 py-1 bg-blue-100 text-blue-700 rounded text-xs font-medium hover:bg-blue-200 transition-colors"
    tag.dataset.action = "click->filter#removeDomain"
    tag.dataset.value = domain
    tag.innerHTML = `
      ${domain}
      <svg class="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" /></svg>
    `
    this.domainTagsTarget.appendChild(tag)
  }


}
