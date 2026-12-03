Instance: ServiceRequest-ctDNA
InstanceOf: ServiceRequest
Title: "ServiceRequest ctDNA Example"
Description: "Laboratory order for M4.14 Non-Small Cell Lung Cancer ctDNA testing for Theon SHEFFIELD from Sheffield Teaching Hospitals NHS Foundation Trust, as held by Lab 1 with its Order Filler Number and Placer Group Number (LAB-2)"

* meta.versionId = "1.0"

// The Order Placer's number, from the Laboratory Order (LAB-1) GenomicsOrderMessage-ctDNA-OrderPlacer
* identifier[OrderPlacerNumber].type = $v2-0203#PLAC
* identifier[OrderPlacerNumber].value = "RHQ-26-07731"
* identifier[OrderPlacerNumber].system = "http://www.acme.org/servicerequest/RHQ"
* identifier[OrderPlacerNumber].assigner.identifier.system = $ods-code
* identifier[OrderPlacerNumber].assigner.identifier.value = "RHQ"

* identifier[OrderFillerNumber].type = $v2-0203#FILL
* identifier[OrderFillerNumber].value = "T26-59XG"
* identifier[OrderFillerNumber].system = "https://fhir.nwgenomics.nhs.uk/iGene/TestAccessionIdentifier"
* identifier[OrderFillerNumber].assigner.identifier.system = $ods-code
* identifier[OrderFillerNumber].assigner.identifier.value = "699X0"

* requisition
  * type = $v2-0203#PGN
  * value = "R26-15AY"
  * system = "https://fhir.nwgenomics.nhs.uk/iGene/ReferralIdentifier"
  * assigner.identifier.system = $ods-code
  * assigner.identifier.value = "699X0"

* status = #active
* intent = #order

* category[GenomicProcedure] = $sct#116148004 "Molecular genetics procedure"

//* authoredOn = "2025-09-29"

* code = $test-directory#M4.14

* requester
  * type = #PractitionerRole
  * identifier.system = $ods-code
  * identifier.value = "RHQ"
  * reference = "urn:uuid:4446ab81-35ef-49cb-b2fe-1d6f1a0dcc02"

* subject.reference = "urn:uuid:2160525b-0168-4f40-8ebf-9b053052a62c"
* subject.display = "Theon SHEFFIELD"
* subject.identifier
  * system = "https://fhir.nhs.uk/Id/nhs-number"
  * value = "9737873858"


* performer[+]
  * type = #Organization
  * identifier.system = $ods-code
  * identifier.value = "699X0"

* specimen[+].reference = "urn:uuid:b930b4c4-327a-4728-8bb9-f90061914cc5"

* reasonCode[+]
  * coding[+]
    * code = #M4
    * system = $GCC
