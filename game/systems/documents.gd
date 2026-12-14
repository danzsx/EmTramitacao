extends RefCounted

const LABELS := ["Deferir","Devolver","Indeferir"]
const MARKS := ["DEFERIDO","DEVOLVIDO","INDEFERIDO"]
const RULES := ["Em ordem. O pedido pode seguir.","Falta a assinatura. Devolva para correção.","A via é uma cópia. Devolva para correção.","A data ainda não chegou. Indefira o pedido.","A decisão sobre o ipê é sua. Observe a praça."]
const ANSWERS := [0,1,1,2,0]
var cases:Dictionary={}

func _init() -> void:
	for doc in JSON.parse_string(FileAccess.get_file_as_string("res://narrative/documents.json")):
		doc.rule=int(doc.rule)
		cases[doc.id]=doc

func next_case(state,limit:int) -> Dictionary:
	for i in range(1,limit+1):
		var id := str(state.data.day*100+i)
		if not state.data.docs.has(id): return cases[id]
	return {}

func review(state,doc:Dictionary,choice:int,auto:bool) -> String:
	var correct:bool=choice==ANSWERS[doc.rule] or doc.rule==4
	if not state.stamp(doc.id,choice,auto,correct): return ""
	if not auto and doc.rule!=0: state.note("Nº "+doc.id+" · "+doc.title+" — "+doc.person)
	return ("Em conformidade. " if correct else "Ressalva da chefia. ")+RULES[doc.rule]
