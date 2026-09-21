variable "name" {
  description = "Name prefix the origin access control and the CloudFront function are named with."
  type        = string
}

variable "bucket_name" {
  description = "Name of the private bucket the built client is served out of."
  type        = string
}

variable "bucket_description" {
  description = "Description of the origin access control signing CloudFront's reads of the bucket."
  type        = string
  default     = "Signs CloudFront's reads of the web bucket."
}

variable "domain_name" {
  description = "Primary domain the certificate is issued for."
  type        = string
}

variable "subject_alternative_names" {
  description = "Extra names on the certificate, such as the wildcard covering tenant subdomains."
  type        = list(string)
  default     = []
}

variable "aliases" {
  description = "Names the distribution answers on."
  type        = list(string)
}

variable "hosted_zone_id" {
  description = "Zone the DNS validation records of the certificate are written into."
  type        = string
}

variable "price_class" {
  description = "CloudFront price class; PriceClass_100 is Europe, Israel and North America only."
  type        = string
  default     = "PriceClass_100"
}

variable "default_root_object" {
  description = "Object CloudFront serves for a request to the root of the distribution."
  type        = string
  default     = "index.html"
}

variable "minimum_protocol_version" {
  description = "Lowest TLS version the viewer certificate accepts."
  type        = string
  default     = "TLSv1.2_2021"
}

variable "error_responses" {
  description = "Origin statuses rewritten before they reach the viewer; a single-page app maps 403 and 404 to its index."
  type = list(object({
    error_code         = number
    response_code      = number
    response_page_path = string
  }))
  default = []
}

variable "api_origin_domain_name" {
  description = "Host of a second origin a path pattern is routed to uncached; no API origin and no API behaviour are created when null."
  type        = string
  default     = null
}

variable "api_origin_path_pattern" {
  description = "Path pattern routed to the API origin."
  type        = string
  default     = "/api/*"
}

variable "api_origin_extra_path_patterns" {
  description = "Further path patterns routed to the API origin with the same uncached behaviour, after api_origin_path_pattern."
  type        = list(string)
  default     = []
}

variable "api_origin_custom_header_name" {
  description = "Header CloudFront adds to every request to the API origin, which the origin can require; none is added when null."
  type        = string
  default     = null
}

variable "api_origin_custom_header_value" {
  description = "Value of api_origin_custom_header_name; a secret the origin checks. It is a scalar, not part of a map, because a sensitive value cannot be used to build a for_each."
  type        = string
  default     = null
  sensitive   = true
}

variable "viewer_request_function_name" {
  description = "Name of the CloudFront Function; defaults to <name>-viewer-request when null."
  type        = string
  default     = null
}

variable "viewer_request_function_code" {
  description = "CloudFront Function source run on viewer-request of the API behaviour; none is created when null."
  type        = string
  default     = null
}
