variable "region" {
  description = "One Region for the whole lab (workbook p.2 suggests Mumbai)."
  type        = string
  default     = "ap-south-1"
}

variable "student_name" {
  description = "Your name. Used for the Student tag."
  type        = string
}

variable "my_public_ip" {
  description = "Your current public IPv4 address WITHOUT /32 (e.g. 203.0.113.7). Find it with: curl -s https://checkip.amazonaws.com"
  type        = string

  validation {
    condition     = can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}$", var.my_public_ip)) && var.my_public_ip != "0.0.0.0"
    error_message = "Provide a single IPv4 address such as 203.0.113.7 (no /32, never 0.0.0.0)."
  }
}

variable "instance_type" {
  description = "Instructor-approved small x86 type (workbook p.7)."
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "EC2 key pair created in the console (workbook p.7 step 1). The .pem stays on your laptop."
  type        = string
  default     = "ewb-lab"
}

variable "availability_zone" {
  description = "Same AZ for every subnet. Leave empty to use the first AZ in the Region."
  type        = string
  default     = ""
}

# ---- Staged-lab switches -------------------------------------------------

variable "enable_peering" {
  description = "Phase 1: false = baseline (no peering, no peer routes). Phase 2: true = peering + routes."
  type        = bool
  default     = false
}

variable "enable_app_b_icmp_rule" {
  description = "Controlled failure (workbook p.11): set false to remove ONLY the App-B ICMP Echo rule, then true to restore it."
  type        = bool
  default     = true
}
