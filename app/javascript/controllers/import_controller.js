import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["modal", "form", "fileInput", "fileLabel", "fileName", "submitButton", "message", "loading", "dropzone"]

  open(event) {
    event.preventDefault()
    event.stopPropagation()
    if (this.hasModalTarget) {
      this.modalTarget.classList.remove("hidden")
      document.body.style.overflow = "hidden"
    } else {
      console.error("Import controller: modal target not found")
    }
  }

  close(event) {
    this.modalTarget.classList.add("hidden")
    document.body.style.overflow = ""
    this.reset()
  }

  stopPropagation(event) {
    event.stopPropagation()
  }

  handleFileSelect(event) {
    const file = event.target.files[0]
    if (file) {
      if (file.type !== "application/json" && !file.name.endsWith(".json")) {
        this.showMessage("Please select a JSON file.", "error")
        this.fileInputTarget.value = ""
        this.submitButtonTarget.disabled = true
        return
      }

      if (file.size > 100 * 1024 * 1024) {
        this.showMessage("File size must be less than 100MB.", "error")
        this.fileInputTarget.value = ""
        this.submitButtonTarget.disabled = true
        return
      }

      const fileNameSpan = this.fileNameTarget.querySelector("span")
      if (fileNameSpan) {
        fileNameSpan.textContent = file.name
      } else {
        this.fileNameTarget.textContent = file.name
      }
      this.fileNameTarget.classList.remove("hidden")
      this.fileLabelTarget.textContent = "Change file"
      if (this.submitButtonTarget) {
        this.submitButtonTarget.disabled = false
      }
      this.hideMessage()
    }
  }

  handleDrop(event) {
    event.preventDefault()
    event.stopPropagation()
    this.dropzoneTarget.classList.remove("border-blue-400")

    const file = event.dataTransfer.files[0]
    if (file) {
      this.fileInputTarget.files = event.dataTransfer.files
      this.handleFileSelect({ target: { files: [file] } })
    }
  }

  handleDragOver(event) {
    event.preventDefault()
    event.stopPropagation()
    this.dropzoneTarget.classList.add("border-blue-400")
  }

  handleDragLeave(event) {
    event.preventDefault()
    event.stopPropagation()
    this.dropzoneTarget.classList.remove("border-blue-400")
  }

  connect() {
    if (!this.hasModalTarget) {
      console.error("Import controller: modal target not found on connect")
      return
    }

    if (this.dropzoneTarget && this.fileInputTarget) {
      this.dropzoneTarget.addEventListener("click", () => {
        this.fileInputTarget.click()
      })
    }

    if (this.dropzoneTarget) {
      this.dropzoneTarget.addEventListener("dragover", this.handleDragOver.bind(this))
      this.dropzoneTarget.addEventListener("dragleave", this.handleDragLeave.bind(this))
      this.dropzoneTarget.addEventListener("drop", this.handleDrop.bind(this))
    }

    if (this.formTarget) {
      this.formTarget.addEventListener("submit", this.handleSubmit.bind(this))
      this.formTarget.addEventListener("turbo:submit-start", this.handleSubmitStart.bind(this))
      this.formTarget.addEventListener("turbo:submit-end", this.handleSubmitEnd.bind(this))
    }
  }

  disconnect() {
    if (this.dropzoneTarget) {
      this.dropzoneTarget.removeEventListener("dragover", this.handleDragOver.bind(this))
      this.dropzoneTarget.removeEventListener("dragleave", this.handleDragLeave.bind(this))
      this.dropzoneTarget.removeEventListener("drop", this.handleDrop.bind(this))
    }
    if (this.formTarget) {
      this.formTarget.removeEventListener("submit", this.handleSubmit.bind(this))
      this.formTarget.removeEventListener("turbo:submit-start", this.handleSubmitStart.bind(this))
      this.formTarget.removeEventListener("turbo:submit-end", this.handleSubmitEnd.bind(this))
    }
  }

  handleSubmit(event) {
    if (!this.fileInputTarget.files[0]) {
      event.preventDefault()
      this.showMessage("Please select a file.", "error")
      return false
    }
    return true
  }

  handleSubmitStart(event) {
    this.loadingTarget.classList.remove("hidden")
    if (this.submitButtonTarget) {
      this.submitButtonTarget.disabled = true
    }
    this.hideMessage()
  }

  async handleSubmitEnd(event) {
    this.loadingTarget.classList.add("hidden")
    if (this.submitButtonTarget) {
      this.submitButtonTarget.disabled = false
    }

    if (event.detail && event.detail.fetchResponse) {
      try {
        const response = event.detail.fetchResponse.response
        if (response.ok) {
          const data = await response.json()
          this.handleResponse(data)
        } else {
          const errorData = await response.json().catch(() => ({ error: "An error occurred while importing." }))
          this.showMessage(errorData.error || "An error occurred while importing. Please try again.", "error")
        }
      } catch (e) {
        console.error("Error handling response:", e)
        this.showMessage("An error occurred while importing. Please try again.", "error")
      }
    } else if (event.detail && event.detail.success === false) {
      this.showMessage("An error occurred while importing. Please try again.", "error")
    }
  }

  handleResponse(data) {
    if (data.valid_count > 0 || data.invalid_count === 0) {
      const message = data.invalid_count > 0
        ? `Imported ${data.valid_count} entries. ${data.invalid_count} entries were invalid and skipped.`
        : `Successfully imported ${data.valid_count} entries.`
      this.showMessage(message, "success")
      setTimeout(() => {
        this.close()
        window.location.reload()
      }, 2000)
    } else {
      this.showMessage("No valid entries found in the file.", "error")
    }
  }

  showMessage(text, type) {
    if (this.messageTarget) {
      this.messageTarget.textContent = text
      this.messageTarget.className = `text-sm font-medium ${
        type === "error" ? "text-red-800 bg-red-50 border border-red-200" : "text-green-800 bg-green-50 border border-green-200"
      } px-4 py-3 rounded-lg`
      this.messageTarget.classList.remove("hidden")
    }
  }

  hideMessage() {
    if (this.messageTarget) {
      this.messageTarget.classList.add("hidden")
    }
  }

  reset() {
    if (this.formTarget) {
      this.formTarget.reset()
    }
    if (this.fileNameTarget) {
      this.fileNameTarget.classList.add("hidden")
    }
    if (this.fileLabelTarget) {
      this.fileLabelTarget.textContent = "Click to upload"
    }
    if (this.submitButtonTarget) {
      this.submitButtonTarget.disabled = true
    }
    if (this.loadingTarget) {
      this.loadingTarget.classList.add("hidden")
    }
    this.hideMessage()
  }
}

