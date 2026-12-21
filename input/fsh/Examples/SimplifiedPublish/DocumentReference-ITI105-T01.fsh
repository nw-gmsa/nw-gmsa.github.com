Instance: DocumentReference-ITI105-T01
InstanceOf: DocumentReference
Title: "ITI-105 Simplified Publish, without the document (T01 equivalent)"
Description: """
The body of an IHE MHD Simplified Publish [ITI-105] (`POST [base]/DocumentReference`) that points to the document
instead of carrying it: the equivalent of HL7 v2 `MDM_T01` (original document notification) and of the repository's
`T01` event. `content.attachment.url` is the document on the Regional Genomic Document API, which the recipient
retrieves with Retrieve Document [ITI-68], authorised with IHE IUA.

The RIE sends this to Lancashire and South Cumbria (`QE1.IHE_ITI-105`), for patients whose GP practice is in ICB
QE1. The subject is the NHS Number alone: the recipient doesn't know the repository's Patient.

IHE's Simplified Publish carries the document in `attachment.data`; this pointer form is a regional variant of it.
See DocumentReference-ITI105-T02 for the document carried inline.
"""
Usage: #example

* masterIdentifier.system = "urn:ietf:rfc:3986"
* masterIdentifier.value = "https://gen-tie-test.nwgenomics.nhs.uk/cdr/fhir/r4/DocumentReference/94bf65ba-cd6c-4601-b339-6d547f424646"

* identifier[+].value = "94bf65ba-cd6c-4601-b339-6d547f424646"
* identifier[=].system = "http://www.example.org/documentreference/identifier"
* identifier[=].assigner.identifier.system = $ods-code
* identifier[=].assigner.identifier.value = "699X0"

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
* context.related[DiagnosticReport].type = "DiagnosticReport"
* context.related[DiagnosticReport].identifier.type = $v2-0203#FILL
* context.related[DiagnosticReport].identifier.system = "http://www.acme.org/diagnosticreport/identifiers"
* context.related[DiagnosticReport].identifier.value = "25edee2b-add8-4522-9fa2-1ee8f229bd75"
* context.related[DiagnosticReport].identifier.assigner.identifier.system = $ods-code
* context.related[DiagnosticReport].identifier.assigner.identifier.value = "699X0"
* context.related[OrderPlacerNumber]
  * type = "ServiceRequest"
  * identifier.type = $v2-0203#PLAC
  * identifier.system = "http://www.acme.org/servicerequest"
  * identifier.value = "1001166717"
  * identifier.assigner.identifier.system = $ods-code
  * identifier.assigner.identifier.value = "699X0"

* content[+]
  * attachment.contentType = #application/pdf
  * attachment.url = "https://gen-tie-test.nwgenomics.nhs.uk/cdr/fhir/r4/Binary/d6eeedd1-92d3-45b9-bf33-6401e804425f"
