// Endpoint gossip between Regional Integration Engines (RIEs): see EndpointGossip.md
// Implemented by RIE-SourceCode RIE.NetworkMap.Registry (Serve, Gossip, Search) and RIE.NetworkMap.GossipService

Instance: gossip
InstanceOf: OperationDefinition
Title: "Endpoint Gossip"
Usage: #definition

* url = "https://fhir.nwgenomics.nhs.uk/OperationDefinition/gossip"
* status = #draft
* kind = #operation
* code = #gossip
* name = "Gossip"
* system = true
* type = false
* instance = false
* affectsState = false
* description = """
Reads the Endpoint sets a Regional Integration Engine (RIE) holds, so that RIEs on separate servers can share their Endpoints without a central registry, by pull (gossip). See [Endpoint Gossip](EndpointGossip.html).

- **With no parameter**, the digest: a `Parameters` resource with one `set` for each network whose Endpoint set the RIE holds (its own, and every other it has read), with the set's `version` and times.
- **With `network`**, that network's Endpoint set, returned directly as a `Binary` (`contentType` `application/fhir+json; fhirVersion=5.0`) whose data is the set as its maker made and signed it: a FHIR R5 `Bundle` (type `collection`) of `Endpoint` resources.

It has no side effects, so it is invoked with `GET`.
"""
* comment = """
An RIE answers `$gossip` only for the other RIEs' bridges (in the RIE, `FHIR.Server`'s `NetworkMapCallers`), over the connections that already carry orders and reports, and refuses anyone else (`403`). It is answered from the RIE's registry of Endpoint sets and never reaches the FHIR repository.

The two responses have different shapes: the digest is a `Parameters` resource with the `set` parameters below; one network's set is the `return` parameter, a single resource, so it is returned as itself (the `Binary`), as FHIR's operation rules allow.

The set inside the `Binary` is FHIR R5, the version the network's Endpoints are maintained in, and it is not converted, because it carries the maker's signature (`Bundle.signature`). To read Endpoints as FHIR R4, search `Endpoint` instead (IHE mCSD [ITI-90]), which an RIE answers from the same sets.

Any other parameter is refused (`400`), as is an unknown network (`404`).
"""
* parameter[+].name = #network
* parameter[=].use = #in
* parameter[=].min = 0
* parameter[=].max = "1"
* parameter[=].type = #code
* parameter[=].documentation = "The network whose Endpoint set to return: its Genomic Laboratory Hub's ODS code, e.g. `699X0` (North West), `699N0` (North East and Yorkshire), `69A70` (London North Thames). Absent: the digest."

* parameter[+].name = #set
* parameter[=].use = #out
* parameter[=].min = 0
* parameter[=].max = "*"
* parameter[=].documentation = "The digest (no `network`): one for each Endpoint set held."
* parameter[=].part[+].name = #network
* parameter[=].part[=].use = #out
* parameter[=].part[=].min = 1
* parameter[=].part[=].max = "1"
* parameter[=].part[=].type = #code
* parameter[=].part[=].documentation = "The network whose set it is: its GLH's ODS code (the set's `Bundle.id`)"
* parameter[=].part[+].name = #version
* parameter[=].part[=].use = #out
* parameter[=].part[=].min = 1
* parameter[=].part[=].max = "1"
* parameter[=].part[=].type = #string
* parameter[=].part[=].documentation = "The set's version (`Bundle.meta.versionId`): a number that only goes up (the time in seconds when made, or one more than the last). A reader fetches the set when this is higher than the version it holds."
* parameter[=].part[+].name = #lastUpdated
* parameter[=].part[=].use = #out
* parameter[=].part[=].min = 0
* parameter[=].part[=].max = "1"
* parameter[=].part[=].type = #instant
* parameter[=].part[=].documentation = "When its maker made this version (`Bundle.meta.lastUpdated`)"
* parameter[=].part[+].name = #confirmed
* parameter[=].part[=].use = #out
* parameter[=].part[=].min = 0
* parameter[=].part[=].max = "1"
* parameter[=].part[=].type = #instant
* parameter[=].part[=].documentation = "The heartbeat: when its maker last made the set, changed or not (every round), or last read it from a directory. Passed on by every RIE. Absent for an uploaded set, which has no heartbeat. Not signed."

* parameter[+].name = #return
* parameter[=].use = #out
* parameter[=].min = 0
* parameter[=].max = "1"
* parameter[=].type = #Binary
* parameter[=].documentation = "With `network`: the network's Endpoint set, a FHIR R5 `Bundle` (type `collection`) of `Endpoint` resources, as `Binary.data` (`contentType` `application/fhir+json; fhirVersion=5.0`)."


Instance: Endpoint-network
InstanceOf: SearchParameter
Title: "Endpoint network"
Usage: #definition

* url = "https://fhir.nwgenomics.nhs.uk/SearchParameter/Endpoint-network"
* name = "network"
* status = #draft
* description = "The network whose Endpoint set the Endpoint is in: its Genomic Laboratory Hub's ODS code (e.g. 699X0). An RIE's Endpoint search (IHE mCSD ITI-90) sets meta.source to it. See [Endpoint Gossip](EndpointGossip.html)."
* code = #network
* base = #Endpoint
* type = #token
* expression = "Endpoint.meta.source"


CodeSystem: NetworkEndpointSet
Id: network-endpoint-set
Title: "Network Endpoint Set"
Description: "Tags a FHIR Bundle as a network's Endpoint set, for Endpoint gossip between RIEs. See [Endpoint Gossip](EndpointGossip.html)."
* ^url = "https://fhir.nwgenomics.nhs.uk/CodeSystem/network-endpoint-set"
* ^status = #draft
* ^caseSensitive = true
* ^experimental = false
* #endpoint-set "Endpoint set" "A network's Endpoint set: a Bundle (type collection) of the Endpoints the network maintains, id and identifier the network's ODS code, meta.versionId its version"

CodeSystem: EndpointSource
Id: endpoint-source
Title: "Endpoint Source"
Description: "Where an Endpoint in an Endpoint set comes from, when it isn't in the network's reviewed directory. See [Endpoint Gossip](EndpointGossip.html)."
* ^url = "https://fhir.nwgenomics.nhs.uk/CodeSystem/endpoint-source"
* ^status = #draft
* ^caseSensitive = true
* ^experimental = false
* #production "Production" "Calculated from the RIE production's configuration (a delivery item's operation with no Endpoint in the network directory)"


Extension: NetworkEndpointSetProduction
Id: network-endpoint-set-production
Title: "Network Endpoint Set Production"
Description: "On an Endpoint set's meta: the RIE production that made the set. See [Endpoint Gossip](EndpointGossip.html)."
* ^url = "https://fhir.nwgenomics.nhs.uk/StructureDefinition/network-endpoint-set-production"
* ^status = #draft
* ^context[+].type = #element
* ^context[=].expression = "Meta"
* extension contains production 0..1 and namespace 0..1 and app 0..1
* extension[production] ^short = "The production's name"
* extension[production].value[x] only string
* extension[namespace] ^short = "The production's namespace"
* extension[namespace].value[x] only string
* extension[app] ^short = "The namespace's portal application, for links to the production's items"
* extension[app].value[x] only string

Extension: NetworkEndpointSetUpload
Id: network-endpoint-set-upload
Title: "Network Endpoint Set Upload"
Description: "On an Endpoint set's meta: the set was uploaded by a person, for a network with no RIE (e.g. London North Thames), and made by the RIE it was uploaded to, which signs it. See [Endpoint Gossip](EndpointGossip.html)."
* ^url = "https://fhir.nwgenomics.nhs.uk/StructureDefinition/network-endpoint-set-upload"
* ^status = #draft
* ^context[+].type = #element
* ^context[=].expression = "Meta"
* extension contains by 1..1 and at 0..1 and rie 1..1
* extension[by] ^short = "Who uploaded it (the RIE's user)"
* extension[by].value[x] only string
* extension[at] ^short = "When it was uploaded"
* extension[at].value[x] only instant
* extension[rie] ^short = "The network of the RIE it was uploaded to (its GLH's ODS code): the set's signer"
* extension[rie].value[x] only code

Extension: NetworkEndpointSetDirectory
Id: network-endpoint-set-directory
Title: "Network Endpoint Set Directory"
Description: "On an Endpoint set's meta: the set was made by an RIE from the Endpoints it read from a directory (IHE mCSD ITI-90, e.g. NHS England's), for a network with no RIE. See [Endpoint Gossip](EndpointGossip.html)."
* ^url = "https://fhir.nwgenomics.nhs.uk/StructureDefinition/network-endpoint-set-directory"
* ^status = #draft
* ^context[+].type = #element
* ^context[=].expression = "Meta"
* extension contains source 1..1 and rie 1..1
* extension[source] ^short = "The connection (the RIE's FHIR operation) the directory was read through"
* extension[source].value[x] only string
* extension[rie] ^short = "The network of the RIE that read it (its GLH's ODS code): the set's signer"
* extension[rie].value[x] only code

Extension: EndpointProductionItem
Id: endpoint-production-item
Title: "Endpoint Production Item"
Description: "On an Endpoint in an Endpoint set: the state of the RIE production item that is the Endpoint (no patient data). See [Endpoint Gossip](EndpointGossip.html)."
* ^url = "https://fhir.nwgenomics.nhs.uk/StructureDefinition/endpoint-production-item"
* ^status = #draft
* ^context[+].type = #element
* ^context[=].expression = "Endpoint"
* extension contains id 0..1 and class 0..1 and enabled 0..1 and queued 0..1 and comment 0..1
* extension[id] ^short = "The item's id in the production"
* extension[id].value[x] only string
* extension[class] ^short = "The item's class"
* extension[class].value[x] only string
* extension[enabled] ^short = "Whether the item is enabled"
* extension[enabled].value[x] only boolean
* extension[queued] ^short = "How many messages are queued for it"
* extension[queued].value[x] only integer
* extension[comment] ^short = "The item's comment"
* extension[comment].value[x] only string

Extension: EndpointConfiguredBy
Id: endpoint-configured-by
Title: "Endpoint Configured By"
Description: "On an Endpoint in an Endpoint set: a delivery item of the RIE production that sends to it, and the setting that names it. Repeats, one for each. See [Endpoint Gossip](EndpointGossip.html)."
* ^url = "https://fhir.nwgenomics.nhs.uk/StructureDefinition/endpoint-configured-by"
* ^status = #draft
* ^context[+].type = #element
* ^context[=].expression = "Endpoint"
* extension contains item 1..1 and setting 1..1 and event 0..1
* extension[item] ^short = "The delivery item (e.g. Router.ReportDelivery)"
* extension[item].value[x] only string
* extension[setting] ^short = "Its setting that names the Endpoint's item (e.g. R01Services)"
* extension[setting].value[x] only string
* extension[event] ^short = "The message type it sends there (e.g. ORU_R01)"
* extension[event].value[x] only code


Instance: gossip-digest
InstanceOf: Parameters
Title: "Endpoint Gossip digest"
Description: "The North West RIE's answer to GET [base]/$gossip: the Endpoint sets it holds, its own (699X0), NE&Y's (699N0), and London North Thames's (69A70, read from NHS England's directory)."
Usage: #example
* parameter[+].name = "set"
* parameter[=].part[+].name = "network"
* parameter[=].part[=].valueCode = #699N0
* parameter[=].part[+].name = "version"
* parameter[=].part[=].valueString = "1798023751"
* parameter[=].part[+].name = "lastUpdated"
* parameter[=].part[=].valueInstant = "2026-12-23T11:02:31Z"
* parameter[=].part[+].name = "confirmed"
* parameter[=].part[=].valueInstant = "2026-12-23T11:21:11Z"
* parameter[+].name = "set"
* parameter[=].part[+].name = "network"
* parameter[=].part[=].valueCode = #699X0
* parameter[=].part[+].name = "version"
* parameter[=].part[=].valueString = "1798024805"
* parameter[=].part[+].name = "lastUpdated"
* parameter[=].part[=].valueInstant = "2026-12-23T11:20:05Z"
* parameter[=].part[+].name = "confirmed"
* parameter[=].part[=].valueInstant = "2026-12-23T11:21:11Z"
* parameter[+].name = "set"
* parameter[=].part[+].name = "network"
* parameter[=].part[=].valueCode = #69A70
* parameter[=].part[+].name = "version"
* parameter[=].part[=].valueString = "1798024935"
* parameter[=].part[+].name = "lastUpdated"
* parameter[=].part[=].valueInstant = "2026-12-23T11:23:55Z"
* parameter[=].part[+].name = "confirmed"
* parameter[=].part[=].valueInstant = "2026-12-23T11:23:55Z"
