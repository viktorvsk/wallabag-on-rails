import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form", "tagsInput", "tagsExcludeInput", "page"]
  static values = { debounceDelay: Number }

  connect() {
    this.debounceDelayValue = this.debounceDelayValue || 500
    this.searchTimeout = null
  }

  clear() {
    const form = this.formTarget
    const inputs = form.querySelectorAll("input, select")
    inputs.forEach(input => {
      if (input.type !== "hidden" && input.name !== "page") {
        input.value = ""
      }
    })
    this.pageTarget.value = 1
    form.submit()
  }

  updateStatus(event) {
    this.pageTarget.value = 1
    this.submitForm()
  }

  updateDomain(event) {
    this.pageTarget.value = 1
    this.submitForm()
  }

  updateReadingTime(event) {
    this.pageTarget.value = 1
    this.debouncedSubmit()
  }

  updateTags(event) {
    this.pageTarget.value = 1
    this.debouncedSubmit()
  }

  updateExcludeTags(event) {
    this.pageTarget.value = 1
    this.debouncedSubmit()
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

  toggleTag(event) {
    const tag = event.currentTarget.dataset.tag
    const tagsInput = this.tagsInputTarget
    const currentTags = tagsInput.value.split(",").map(t => t.trim()).filter(t => t.length > 0)

    if (currentTags.includes(tag)) {
      const newTags = currentTags.filter(t => t !== tag)
      tagsInput.value = newTags.join(", ")
    } else {
      currentTags.push(tag)
      tagsInput.value = currentTags.join(", ")
    }
    
    this.pageTarget.value = 1
    this.submitForm()
  }

  toggleExcludeTag(event) {
    const tag = event.currentTarget.dataset.tag
    const tagsInput = this.tagsExcludeInputTarget


    const currentTags = tagsInput.value.split(",").map(t => t.trim()).filter(t => t.length > 0)
    
    if (currentTags.includes(tag)) {
      const newTags = currentTags.filter(t => t !== tag)
      tagsInput.value = newTags.join(", ")
    } else {
      currentTags.push(tag)
      tagsInput.value = currentTags.join(", ")
    }
    
    this.pageTarget.value = 1
    this.submitForm()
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
}
