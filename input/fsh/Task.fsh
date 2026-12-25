Profile: Task
Parent: http://hl7.org/fhir/StructureDefinition/Task
Id: Task
Description: """
`Diagnostic` Based on [FHIR Workflow](https://hl7.org/fhir/R4/workflow.html), and aligned with the HL7 [Clinical Order
Workflows (CoW)](https://build.fhir.org/ig/HL7/fhir-cow-ig/en/) [Coordination Task](https://build.fhir.org/ig/HL7/fhir-cow-ig/en/StructureDefinition-coordination-task.html)
(1.0.0-ballot): `identifier` 1..\*, `code` 1..1, and `focus` 1..1, the request being fulfilled. CoW is not a dependency
of this guide while it is in ballot.

The Task is the status of an order, the FHIR equivalent of HL7 v2 `OSU^O51` ([PCC-55](PCC-55.html),
[PCC-56](PCC-56.html), [PCC-57](PCC-57.html)). In CoW's examples the placer creates the Task and the filler updates it;
in FHIR Messaging the filler (the laboratory) sends the Task, which CoW allows where there is no shared FHIR server.
"""

//* ^keyword[+] = #core "Core"
//* ^keyword[+] = #workflow "Patient Care Workflow"

* identifier 1..* MS
* identifier only CorrelationIdentifier
* identifier ^short = "The Order Placer Number of the order (focus) - HL7 v2 ORC-2"
* identifier ^comment = "CoW Coordination Task: the placer populates the identifier, and follow-up messages are matched to the order by it. Use the Order Placer Number (type `PLAC`), the same value as the focus ServiceRequest's identifier."

* groupIdentifier only CorrelationIdentifier
* groupIdentifier MS

* status MS
* status ^comment = "As in HL7 Clinical Order Workflows: `rejected` when the order is declined before it is accepted (Referral Decline [PCC-55]); `failed` when it was accepted and then cannot be done, for example the sample is unsuitable (Referral Decline after acceptance [PCC-56], or a specimen rejected, S44). Both are HL7 v2 ORC-1 `UA`, ORC-5 `CA`, with businessStatus `declined` (or `specimen-unsuitable`) and the reason in statusReason."
* businessStatus MS
* businessStatus from ReferralWorkflowStatusVS (extensible)
* businessStatus ^comment = "Referral or order status, with the matching HL7 v2 OSU^O51 ORC-1 / ORC-5 values - see [Referral Request [PCC-55]](PCC-55.html). Extensible so Tasks from other workflows (e.g. NHS England Genomic Order Management Service) are not rejected."
* statusReason MS
* statusReason from ReferralStatusReasonVS (extensible)
* statusReason ^comment = "Reason a referral or order is declined [PCC-55, PCC-56] or cancelled [PCC-58] (HL7 v2 ORC-16). Include text when the reason needs explaining to the referrer."
* intent MS
* code 1..1
* authoredOn 1..1

* for 1..1 MS
* for only Reference(Patient)
* for.identifier only NHSIdentifier

* requester only Reference(PractitionerRole or Organization)
* requester 1..1 MS
* requester.identifier only OrganisationCode

* owner only Reference(PractitionerRole or Organization)
* owner 1..1 MS
* owner.identifier only OrganisationCode

* focus 1..1 MS
* focus only Reference(ServiceRequest)
* focus ^short = "The order being fulfilled"
* focus ^comment = "CoW Coordination Task: the request this Task is acting on. For a sub-order (LAB-35), the sub-order."

* basedOn ^short = "The higher-level order this order fulfils (e.g. the Laboratory Order a sub-order is based on)"
* basedOn ^comment = "Not a copy of focus. CoW: basedOn is a higher-level authorisation; the order being fulfilled is in focus. Absent for a Laboratory Order that fulfils no other order."

* input MS
* input ^slicing.discriminator.type = #pattern
* input ^slicing.discriminator.path = "type"
* input ^slicing.rules = #open
* input ^slicing.ordered = false
* input ^slicing.description = "Slice based on input.type"
* input contains specimen 0..*
* input[specimen] ^short = "A specimen for the order"
* input[specimen] ^comment = "CoW: the Specimen is an input to the Coordination Task. When the specimen is accepted (S43) or rejected (S44), the Specimen is changed and the Task is updated, so two events are raised: the Specimen event (focus Specimen, HL7 v2 S43 / S44) and the Task event (focus Task, CoW order-update). See [Event Notification and Subscription](EventNotification.html#a-specimen-event-and-a-task-event)."
* input[specimen].type = TaskInputOutputParameterType#specimen
* input[specimen].value[x] only Reference(Specimen)
* input[specimen].valueReference.identifier ^comment = "The Placer Specimen Number (SPM-2.1) or the laboratory's Specimen Accession Number (SPM-2.2)"

* output MS
* output ^slicing.discriminator.type = #pattern
* output ^slicing.discriminator.path = "type"
* output ^slicing.rules = #open
* output ^slicing.ordered = false
* output ^slicing.description = "Slice based on output.type"
* output contains referenceResults 0..* and specimen 0..*
* output[specimen] ^short = "A specimen the laboratory could not use"
* output[specimen] ^comment = "HL7 Clinical Order Workflows: when a specimen is rejected (S44, Specimen status unsatisfactory), the Specimen is a Task output and the Task status is failed, with businessStatus specimen-unsuitable and statusReason sample-unsuitable."
* output[specimen].type = TaskInputOutputParameterType#specimen
* output[specimen].value[x] only Reference(Specimen)

* output[referenceResults] ^short = "A report or document issued for the order - an external reference, the content is not carried in the Task"
* output[referenceResults] ^comment = "One entry per report issued, including reports from filler (sub) orders - see [Referral Outcome [PCC-57]](PCC-57.html#genomic-orders-with-multiple-reports)."
* output[referenceResults].type = TaskInputOutputParameterType#reference-results
// External systems (UGR, NRL), so the base resources not NW GMSA profiles
* output[referenceResults].value[x] only Reference(http://hl7.org/fhir/StructureDefinition/DiagnosticReport or http://hl7.org/fhir/StructureDefinition/DocumentReference)
* output[referenceResults].valueReference.reference MS
* output[referenceResults].valueReference.reference ^comment = "Absolute URL of the `DiagnosticReport` in the NHS England Unified Genomic Record (UGR), or of the `DocumentReference` in the NHS England National Record Locator (NRL), where known. Never a reference to a resource in the message or the sender's own repository."
* output[referenceResults].valueReference.type 1..1 MS
* output[referenceResults].valueReference.type ^comment = "`DiagnosticReport` (UGR) or `DocumentReference` (NRL)"
* output[referenceResults].valueReference.identifier 1..1 MS
* output[referenceResults].valueReference.identifier ^comment = "The [Report Identifier](StructureDefinition-ReportIdentifier.html) (type `FILL`, assigned by the laboratory) - the same value as OBR-3 on the report's `ORU_R01` and `DiagnosticReport.identifier`. Required so the Order Placer can match the reference to a report it has already received, as `reference` may be absent."
