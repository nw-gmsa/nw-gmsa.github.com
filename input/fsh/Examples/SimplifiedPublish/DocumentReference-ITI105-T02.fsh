Instance: DocumentReference-ITI105-T02
InstanceOf: http://hl7.org/fhir/StructureDefinition/DocumentReference
Title: "ITI-105 Simplified Publish, with the document (T02 equivalent)"
Description: """
The body of an IHE MHD Simplified Publish [ITI-105] (`POST [base]/DocumentReference`) with the document carried
inline, base64 in `content.attachment.data`: the equivalent of HL7 v2 `MDM_T02` (original document notification and
content), with the content of the Binary (here Binary-Sample).

This is for the NHS England Unified Genomic Record (UGR) Phase 2. The UGR may need it transformed, but it is
described as ITI-105 for now.

It is an instance of the base DocumentReference, not this guide's DocumentReference profile: that profile's
Attachment (NWAttachment) has no `data`, as the guide's documents are retrieved by `url`. See
DocumentReference-ITI105-T01 for the pointer form.
"""
Usage: #example

* masterIdentifier.system = "urn:ietf:rfc:3986"
* masterIdentifier.value = "https://gen-tie-test.nwgenomics.nhs.uk/cdr/fhir/r4/DocumentReference/94bf65ba-cd6c-4601-b339-6d547f424646"

* identifier[+].value = "94bf65ba-cd6c-4601-b339-6d547f424646"
* identifier[=].system = "http://www.example.org/documentreference/identifier"

* status = #current
* date = "2025-01-29T10:37:26+00:00"

* type = $sct#1054161000000101 "Genetic report"

* subject.identifier
  * system = $nhs-number
  * value = "9737383214"
* subject.display = "Jaime Lancaster"

* author[+].identifier.system = $ods-code
* author[=].identifier.value = "699X0"
* custodian.identifier.system = $ods-code
* custodian.identifier.value = "699X0"

* context.event[+] = $test-directory#R240.1

// Report Identifier and Order Placer Number (IHE XDS referenceIdList)
* context.related[+].type = "DiagnosticReport"
* context.related[=].identifier.type = $v2-0203#FILL
* context.related[=].identifier.system = "http://www.acme.org/diagnosticreport/identifiers"
* context.related[=].identifier.value = "25edee2b-add8-4522-9fa2-1ee8f229bd75"
* context.related[+].type = "ServiceRequest"
* context.related[=].identifier.type = $v2-0203#PLAC
* context.related[=].identifier.system = "http://www.acme.org/servicerequest"
* context.related[=].identifier.value = "1001166717"

* content[+]
  * attachment.contentType = #application/pdf
  * attachment.data = "JVBERi0xLjQKMSAwIG9iago8PC9UeXBlIC9DYXRhbG9nCi9QYWdlcyAyIDAgUgo+PgplbmRvYmoK MiAwIG9iago8PC9UeXBlIC9QYWdlcwovS2lkcyBbMyAwIFJdCi9Db3VudCAxCj4+CmVuZG9iagozIDAgb2JqCjw8L1R5cGUgL1BhZ2UKL1BhcmVudCAyIDAgUgovTWVkaWFCb3ggWzAgMCA1OTUgODQy XQovQ29udGVudHMgNSAwIFIKL1Jlc291cmNlcyA8PC9Qcm9jU2V0IFsvUERGIC9UZXh0XQovRm9udCA8PC9GMSA0IDAgUj4+Cj4+Cj4+CmVuZG9iago0IDAgb2JqCjw8L1R5cGUgL0ZvbnQKL1N1YnR5 cGUgL1R5cGUxCi9OYW1lIC9GMQovQmFzZUZvbnQgL0hlbHZldGljYQovRW5jb2RpbmcgL01hY1JvbWFuRW5jb2RpbmcKPj4KZW5kb2JqCjUgMCBvYmoKPDwvTGVuZ3RoIDUzCj4+CnN0cmVhbQpCVAov RjEgMjAgVGYKMjIwIDQwMCBUZAooRHVtbXkgUERGKSBUagpFVAplbmRzdHJlYW0KZW5kb2JqCnhyZWYKMCA2CjAwMDAwMDAwMDAgNjU1MzUgZgowMDAwMDAwMDA5IDAwMDAwIG4KMDAwMDAwMDA2MyAw MDAwMCBuCjAwMDAwMDAxMjQgMDAwMDAgbgowMDAwMDAwMjc3IDAwMDAwIG4KMDAwMDAwMDM5MiAwMDAwMCBuCnRyYWlsZXIKPDwvU2l6ZSA2Ci9Sb290IDEgMCBSCj4+CnN0YXJ0eHJlZgo0OTUKJSVFT0YK"
