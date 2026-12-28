Profile:        ServiceRequest
//Parent:         https://fhir.hl7.org.uk/StructureDefinition/UKCore-ServiceRequest
Parent:         http://hl7.eu/fhir/laboratory/StructureDefinition/ServiceRequest-eu-lab
Id:             ServiceRequest
Title:          "ServiceRequest"
Description:    """
`Diagnostic - Laboratory`
"""

//* ^keyword[+] = #core "Core"
//* ^keyword[+] = #diagnostics "Diagnostics"
//* ^keyword[+] = #genomics "Genomics"

//* extension[additionalContact] ^short = "Do not use, not supported. Use PractitionerRole instead."

* identifier 1..* MS
* identifier only CorrelationIdentifier

* identifier ^slicing.discriminator.type = #value
* identifier ^slicing.discriminator.path = "type"
* identifier ^slicing.rules = #open
* identifier ^slicing.description = "Slice based on the type"
* identifier ^slicing.ordered = false
* identifier contains
  OrderPlacerNumber 0..1 MS and
  OrderFillerNumber 0..1 MS

// Obligations from https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/Diagnostics%20Interoperability%20Handbook/19-InformaticsIssues.md (pathway identifiers)
* identifier[OrderPlacerNumber] only OrderPlacerNumber
* identifier[OrderPlacerNumber] ^short = "Identifier assigned by the Order Placer, or by the Requestor for a sub-order. (HL7 v2 ORC-2/OBR-2 Placer Order Number). Optional for a sub-order (recommended in LAB-36): the placer specimen identifier can identify the sub-order instead"
* identifier[OrderPlacerNumber] insert Obligation(#SHALL:populate, https://fhir.nwgenomics.nhs.uk/ActorDefinition/OrderPlacer)
* identifier[OrderPlacerNumber] insert Obligation(#SHOULD:populate, https://fhir.nwgenomics.nhs.uk/ActorDefinition/Requestor)
* identifier[OrderPlacerNumber] insert Obligation(#SHOULD:populate-if-known, https://fhir.nwgenomics.nhs.uk/ActorDefinition/Subcontractor)
* identifier[OrderPlacerNumber] insert Obligation(#SHOULD:populate-if-known, https://fhir.nwgenomics.nhs.uk/ActorDefinition/OrderFiller)
* identifier[OrderPlacerNumber] insert Obligation(#SHOULD:populate-if-known, https://fhir.nwgenomics.nhs.uk/ActorDefinition/AutomationManager)

* identifier[OrderFillerNumber] only OrderFillerNumber
* identifier[OrderFillerNumber] ^short = "Identifier assigned by the Order Filler, or by the Subcontractor for a sub-order. (HL7 v2 ORC-3/OBR-3 Filler Order Number)"
* identifier[OrderFillerNumber] insert Obligation(#SHALL:populate, https://fhir.nwgenomics.nhs.uk/ActorDefinition/OrderFiller)
* identifier[OrderFillerNumber] insert Obligation(#SHOULD:populate-if-known, https://fhir.nwgenomics.nhs.uk/ActorDefinition/Subcontractor)

* requisition only OrderGroupNumber
* requisition ^short = "Placer Group Number: shared by orders placed together, and in genomics often by every order descending from one referral. (HL7 v2 ORC-4 Placer Group Number)"
* requisition insert Obligation(#SHOULD:populate-if-known, https://fhir.nwgenomics.nhs.uk/ActorDefinition/OrderPlacer)
* requisition insert Obligation(#SHOULD:populate-if-known, https://fhir.nwgenomics.nhs.uk/ActorDefinition/Requestor)
* requisition insert Obligation(#SHOULD:populate-if-known, https://fhir.nwgenomics.nhs.uk/ActorDefinition/OrderFiller)
* requisition insert Obligation(#SHOULD:populate-if-known, https://fhir.nwgenomics.nhs.uk/ActorDefinition/Subcontractor)
* requisition insert Obligation(#SHOULD:populate-if-known, https://fhir.nwgenomics.nhs.uk/ActorDefinition/AutomationManager)

* code ^short = "See [National Genomic Test Directory](https://www.england.nhs.uk/wp-content/uploads/2018/08/rare-and-inherited-disease-eligibility-criteria-v2.pdf)."
* code 1..1 MS
* code from GenomicTestCodes


//* code.coding 1..* MS
//* code.coding ^slicing.discriminator.type = #value
//* code.coding ^slicing.discriminator.path = "system"
//* code.coding ^slicing.rules = #open
//* code.coding ^slicing.description = "Slice based on the system"
//* code.coding ^slicing.ordered = false
//* code.coding contains
//  GenomicTestDirectory 1..1 MS
//  // and PathologyAndLaboratoryMedicine 0..1 and NICIP 0..1

//* code.coding[GenomicTestDirectory] ^short = "Genomic Test Directory"
//* code.coding[GenomicTestDirectory] from GenomicTestCodes

* orderDetail ^short = "Additional order codes"

* orderDetail 0..* MS

* orderDetail.coding 1..* MS
* orderDetail.coding ^slicing.discriminator.type = #value
* orderDetail.coding ^slicing.discriminator.path = "system"
* orderDetail.coding ^slicing.rules = #open
* orderDetail.coding ^slicing.description = "Slice based on the system"
* orderDetail.coding ^slicing.ordered = false
* orderDetail.coding contains
  GenomicTestDirectory 1..1 MS and
  Histotrac 0..1 MS

* orderDetail.coding[GenomicTestDirectory] ^short = "Genomic Test Directory"
* orderDetail.coding[GenomicTestDirectory].system = $GTD

* orderDetail.coding[Histotrac] ^short = "Histotrac Test Code"
* orderDetail.coding[Histotrac].system = $Histotrac
* orderDetail.coding[Histotrac] from HistotracOrderDetail (required)


* category 0..*
* category ^slicing.discriminator.type = #value
* category ^slicing.discriminator.path = "coding.system"
* category ^slicing.rules = #open
* category ^slicing.description = "Slice based on the coding.system"
* category ^slicing.ordered = false
* category contains
  GenomicProcedure 0..1  and GenomicsWholeCaseSequencing 0..1


* category[GenomicProcedure].coding.code = #116148004
* category[GenomicProcedure].coding.system = $sct

* category[GenomicsWholeCaseSequencing] 0..1 MS
* category[GenomicsWholeCaseSequencing].coding.system = "https://fhir.hl7.org.uk/CodeSystem/UKCore-GenomeSequencingCategory"

* encounter 0..1 MS
* encounter ^short = "A reference identifier to the episode/stay/visit number in which the request was created. (HL7 v2 PV1-19)"
* encounter only Reference(HospitalSpell or Visit)
* encounter.identifier only CorrelationIdentifier
* encounter.identifier 0..1 MS
* encounter.identifier insert Obligation(#SHALL:populate-if-known, https://fhir.nwgenomics.nhs.uk/ActorDefinition/OrderFiller)
* encounter.identifier insert Obligation(#SHALL:populate-if-known, https://fhir.nwgenomics.nhs.uk/ActorDefinition/OrderPlacer)
* encounter.identifier insert Obligation(#SHALL:populate-if-known, https://fhir.nwgenomics.nhs.uk/ActorDefinition/AutomationManager)

* requester 1..1 MS
* requester only Reference(PractitionerRole or Organization)
* requester.identifier only OrganisationCode

* performer only Reference(Organization or LaboratoryInformationSystem)
* performer ^slicing.discriminator.type = #value
* performer ^slicing.discriminator.path = "type"
* performer ^slicing.rules = #open
* performer ^slicing.description = "Slice based on the type of the performer"
* performer ^slicing.ordered = false
* performer contains
  organization 0..1 MS and
  laboratoryInformationSystem 0..1 MS

* performer ^short = "External orders (LAB-1, LAB-35 to another organisation): Organization. Internal orders (LAB-4, LAB-35 to another system in the same organisation): Device"
* performer ^comment = "See [ServiceRequest - Performer](StructureDefinition-ServiceRequest.html#performer) for when each slice is used."

* performer[organization] ^short = "The laboratory (ODS code) asked to perform the test. Used for external orders: LAB-1, and LAB-35 to another organisation"
* performer[organization] ^comment = "SHALL be used when the order crosses an organisational boundary (Order Placer to Order Filler in LAB-1, or Requestor to a Subcontractor in another organisation in LAB-35). MAY also be populated on internal orders, where it holds the requester's own ODS code."
* performer[organization].type 1..1
* performer[organization].type = "Organization"
* performer[organization] only Reference(Organization)
* performer[organization].identifier only OrganisationCode

* performer[laboratoryInformationSystem] ^short = "The laboratory system asked to perform the test. Used for internal orders: LAB-4 work orders (e.g. iGene to DLIMS), and LAB-35 sub-orders to another system in the same organisation"
* performer[laboratoryInformationSystem] ^comment = "SHALL be used when the order stays within one organisation, so the ODS code cannot identify the receiving system: LAB-4 (Order Filler to Automation Manager, e.g. iGene to DLIMS) and LAB-35 within the same organisation. Allows that system to search for its own orders, e.g. `ServiceRequest?performer:identifier=https://fhir.nwgenomics.nhs.uk/Id/laboratory-information-system|DLIMS`"
* performer[laboratoryInformationSystem].type 1..1
* performer[laboratoryInformationSystem].type = "Device"
* performer[laboratoryInformationSystem] only Reference(LaboratoryInformationSystem)
* performer[laboratoryInformationSystem].reference ^short = "MAY be populated where the Device is held in the same repository; the identifier is the primary reference"
* performer[laboratoryInformationSystem].identifier 1..1
* performer[laboratoryInformationSystem].identifier ^short = "Identifier of the laboratory system, e.g. DLIMS or OmicsDSS"
* performer[laboratoryInformationSystem].identifier.system 1..1
* performer[laboratoryInformationSystem].identifier.system = "https://fhir.nwgenomics.nhs.uk/Id/laboratory-information-system"
* performer[laboratoryInformationSystem].identifier.value 1..1
* performer[laboratoryInformationSystem] insert Obligation(#SHALL:populate-if-known, https://fhir.nwgenomics.nhs.uk/ActorDefinition/Requestor)
* performer[laboratoryInformationSystem] insert Obligation(#SHALL:populate-if-known, https://fhir.nwgenomics.nhs.uk/ActorDefinition/OrderFiller)

* authoredOn 0..1 MS

* occurrence[x] 0..1

* subject 1..1 MS
* subject only Reference(Patient or FamilyGeneticGroup)
* subject ^short = "The patient. A Family Genetic Group is only used for the dWGS original order, which is out of scope for this guide"
* subject ^comment = "This guide generally references the Patient by identifier (NHS Number). A FamilyGeneticGroup subject is allowed only to support the dWGS original order (the family referral to TOMS), which is not in scope for this guide; orders for individual family members reference the Patient and can carry the family in supportingInfo[familyGeneticGroup]."
* subject.identifier only NHSIdentifier or NGISReferralId or GenomicsPedigreeNumber

* basedOn 0..* MS
* basedOn ^short = "SHALL reference the parent request this ServiceRequest fulfils: for a Sub-Contracted, Reflex or Work Order, the original order (most often by its Order Filler Number); also reanalysis, cascade testing, or Germline Late tests in the Tumour First/Germline Late scenario. (HL7 v2 ORC-8 Parent)"
// The parent request need not be a genomic test, e.g. the original pathology order behind a genomic reflex order
* basedOn only Reference(http://hl7.org/fhir/StructureDefinition/ServiceRequest)
* basedOn.identifier only OrderPlacerNumber or OrderFillerNumber

* priority from RequestPriority (required)

* intent from ServiceRequestIntent (required)

* note

* specimen 0..* MS
* specimen only Reference(Specimen)

* reasonCode
* reasonCode from GenomicClinicalIndicationCodes (preferred)

* reasonReference only Reference(Condition or Observation)

* supportingInfo 0..*
* supportingInfo only Reference(ObservationOrder or QuestionnaireResponseGenomicGeneralAskAtOrderEntry or DocumentReference or FamilyGeneticGroup or DiagnosticReport)

* supportingInfo ^slicing.discriminator.type = #profile
* supportingInfo ^slicing.discriminator.path = "$this.resolve()"
* supportingInfo ^slicing.rules = #open
* supportingInfo ^slicing.description = "Slice based on the coding.system"
* supportingInfo ^slicing.ordered = false
* supportingInfo contains
  OrderEntryQuestions 0..* and questionnaireResponse 0..* and clinicalContext 0..* and familyGeneticGroup 0..1 and priorResult 0..*

* supportingInfo[OrderEntryQuestions] only Reference(ObservationOrder)

* supportingInfo[questionnaireResponse] only Reference(QuestionnaireResponseGenomicGeneralAskAtOrderEntry)
* supportingInfo[questionnaireResponse] ^short = "The completed NW Genomic General Ask At Order Questions, as a QuestionnaireResponse"
* supportingInfo[questionnaireResponse] ^comment = "The Ask At Order Entry form (Questionnaire GenomicGeneralAskAtOrderEntry) as completed by the Order Placer. Its answers can also be sent as Observations (supportingInfo[OrderEntryQuestions], HL7 v2 OBX), which is what HL7 v2 receivers get."

* supportingInfo[clinicalContext] only Reference(DocumentReference)

* supportingInfo[familyGeneticGroup] only Reference(FamilyGeneticGroup)
* supportingInfo[familyGeneticGroup] ^short = "The family tested together with the subject (e.g. dWGS Duo/Trio), identified by the same referral_id / Pedigree Number as ServiceRequest.requisition"

* supportingInfo[priorResult] only Reference(DiagnosticReport)
* supportingInfo[priorResult] ^short = "A prior result sent with the order, e.g. the pathology report and results for a genomic reflex order from pathology (HL7 v2 OML_O21 PRIOR_RESULT group)"

* obeys nw-sr-placer-1 and nw-sr-specimen-subject-1

Invariant: nw-sr-placer-1
Description: "An order from the Order Placer (intent order, original-order or reflex-order) SHALL have an Order Placer Number (HL7 v2 ORC-2). Sub-orders and work orders may use the placer specimen identifier instead. The dWGS original order (subject a FamilyGeneticGroup) is exempt"
Expression: "((intent = 'order' or intent = 'original-order' or intent = 'reflex-order') and subject.type != 'Group') implies identifier.where(type.coding.where(code = 'PLAC').exists()).exists()"
Severity: #error

Invariant: nw-sr-specimen-subject-1
Description: "A Specimen for this order SHOULD have the same subject as the order. Exception: prenatal testing, where a maternal specimen is used for a fetal order"
Expression: "specimen.resolve().all(subject.reference.empty() or %resource.subject.reference.empty() or (subject.reference = %resource.subject.reference) or (subject.identifier.value.exists() and subject.identifier.value = %resource.subject.identifier.value))"
Severity: #warning
