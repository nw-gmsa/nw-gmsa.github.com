// Order Status SubscriptionTopic: where the order is in the laboratory. A FHIR 4.3 (R4B) SubscriptionTopic carried in
// R4 as a Basic resource, using the cross-version profile http://hl7.org/fhir/4.3/StructureDefinition/profile-SubscriptionTopic
// (hl7.fhir.uv.xver-r4b.r4). The updates are changes to the order's Task, as the RIE records the order status
// update OSU^O51 (see the Order Status (O51) examples).

RuleSet: TaskFilter(parameter, description)
* extension[canFilterBy][+]
  * extension[description].valueMarkdown = "{description}"
  * extension[resource].valueUri = "Task"
  * extension[filterParameter].valueString = "{parameter}"

Instance: SubscriptionTopicOrderStatus
InstanceOf: http://hl7.org/fhir/4.3/StructureDefinition/profile-SubscriptionTopic
Title: "SubscriptionTopic - Order Status"
Description: "The Order Status topic: where a laboratory order is in the laboratory - accepted, rejected, cancelled, some results and complete. Each update is a change to the order's Task, the FHIR equivalent of the HL7 v2 order status update OSU^O51. A FHIR 4.3 (R4B) SubscriptionTopic, carried in R4 as a Basic resource."
Usage: #definition
* id = "order-status"
* code = http://hl7.org/fhir/fhir-types#SubscriptionTopic
* modifierExtension[status].valueCode = #draft
* extension[url].valueUri = "https://fhir.nwgenomics.nhs.uk/SubscriptionTopic/order-status"
* extension[title].valueString = "Order Status"
* extension[date].valueDateTime = "2026-12-20"
* extension[description].valueMarkdown = """
Where a laboratory order is in the laboratory. Each update is a change to the order's `Task` in the FHIR Repository,
the FHIR equivalent of the HL7 v2 order status update `OSU^O51`:

| Update | HL7 v2 `OSU^O51` | `Task` |
|---|---|---|
| Accepted | `ORC-1` = `OK`, `ORC-5` = `IP` | `status` accepted |
| Rejected | `ORC-1` = `UA`, `ORC-5` = `CA` | `status` rejected |
| Cancelled | `ORC-1` = `CR`, `ORC-5` = `CA` | `status` cancelled |
| Some results | `ORC-1` = `SC`, `ORC-5` = `A` | `businessStatus` interim-report |
| Complete | `ORC-1` = `SC`, `ORC-5` = `CM` | `status` completed |

There is one `Task` for each order. A Trust subscribes to its own orders by filtering on the `Task` requester.
"""

// Accepted, rejected, cancelled, complete: the Task status changes
* extension[resourceTrigger][0]
  * extension[description].valueMarkdown = "The order is accepted, rejected, cancelled or completed by the laboratory: the `Task` status changes to accepted, rejected, cancelled or completed."
  * extension[resource].valueUri = "http://hl7.org/fhir/StructureDefinition/Task"
  * extension[supportedInteraction][0].valueCode = #create
  * extension[supportedInteraction][1].valueCode = #update
  * extension[queryCriteria]
    * extension[current].valueString = "status=accepted,rejected,cancelled,completed"
    * extension[resultForCreate].valueCode = #test-passes
    * extension[resultForDelete].valueCode = #test-fails
    * extension[requireBoth].valueBoolean = false
  * extension[fhirPathCriteria].valueString = "(%previous.id.empty() or %previous.status != %current.status) and %current.status in ('accepted' | 'rejected' | 'cancelled' | 'completed')"

// Some results: the Task business status changes to interim-report
* extension[resourceTrigger][1]
  * extension[description].valueMarkdown = "Some results are available (`ORC-5` = `A`): the `Task` business status changes to interim-report."
  * extension[resource].valueUri = "http://hl7.org/fhir/StructureDefinition/Task"
  * extension[supportedInteraction][0].valueCode = #update
  * extension[queryCriteria]
    * extension[current].valueString = "business-status=https://fhir.nwgenomics.nhs.uk/CodeSystem/referral-workflow-status|interim-report"
    * extension[resultForDelete].valueCode = #test-fails
    * extension[requireBoth].valueBoolean = false
  * extension[fhirPathCriteria].valueString = "%current.businessStatus.coding.where(system = 'https://fhir.nwgenomics.nhs.uk/CodeSystem/referral-workflow-status' and code = 'interim-report').exists() and %previous.businessStatus.coding.where(code = 'interim-report').empty()"

// The event, with its HL7 Table 0003 code
* extension[eventTrigger][0]
  * extension[description].valueMarkdown = "An order status update: accepted, rejected, cancelled, some results or complete."
  * extension[event].valueCodeableConcept = http://terminology.hl7.org/CodeSystem/v2-0003#O51 "OSU – Order Status Update"
  * extension[resource].valueUri = "http://hl7.org/fhir/StructureDefinition/Task"

// What a subscriber can filter on
* insert TaskFilter(requester, The organisation that placed the order: a Trust's own orders.)
* insert TaskFilter(owner, The laboratory the order is with.)
* insert TaskFilter(patient, The patient the order is for.)
* insert TaskFilter(status, The order status - accepted\, rejected\, cancelled or completed.)

// What a full-resource notification carries: the Task, the order it fulfils and the patient
* extension[notificationShape][0]
  * extension[resource].valueUri = "Task"
  * extension[include][0].valueString = "Task:focus"
  * extension[include][1].valueString = "Task:patient"
