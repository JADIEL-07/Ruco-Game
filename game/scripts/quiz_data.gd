class_name QuizData
extends RefCounted
## Preguntas de verbos modales. "opts"[0] es SIEMPRE la correcta; la interfaz mezcla el orden.
## "why" es la explicacion corta que se muestra despues de responder.

const QUESTIONS := [
	{"q": "Which modal verb shows OBLIGATION?", "opts": ["must", "might", "could"], "why": "We use MUST for rules and strong obligation."},
	{"q": "Which modal verb shows ABILITY?", "opts": ["can", "must", "should"], "why": "CAN means you are able to do something."},
	{"q": "You ___ wear a helmet. It is the law.", "opts": ["must", "might", "would"], "why": "MUST is used for laws and rules."},
	{"q": "I ___ swim when I was five. (past ability)", "opts": ["could", "can", "must"], "why": "COULD is the past of CAN for ability."},
	{"q": "___ I open the window? (asking permission)", "opts": ["May", "Would", "Ought"], "why": "MAY I ...? is a polite way to ask permission."},
	{"q": "Students ___ use phones in the exam. It is forbidden.", "opts": ["mustn't", "may", "could"], "why": "MUSTN'T means it is forbidden."},
	{"q": "You are sick. You ___ see a doctor. (advice)", "opts": ["should", "mustn't", "can't"], "why": "SHOULD is used to give advice."},
	{"q": "Look at the clouds. It ___ rain later. (possibility)", "opts": ["might", "mustn't", "needn't"], "why": "MIGHT shows a possibility, not a sure thing."},
	{"q": "___ you help me, please? (polite request)", "opts": ["Could", "Must", "Might"], "why": "COULD you ...? is a polite request."},
	{"q": "Which sentence is correct?", "opts": ["She can swim.", "She can swims.", "She cans swim."], "why": "After a modal verb we use the base verb."},
	{"q": "After a modal verb we use...", "opts": ["the base verb", "verb + -ing", "verb + -s"], "why": "can + swim, must + go, should + eat."},
	{"q": "What is the negative of CAN?", "opts": ["cannot / can't", "don't can", "can not to"], "why": "Modals make the negative with NOT: can't, mustn't."},
	{"q": "We ___ finish the project today. The boss said it is necessary.", "opts": ["have to", "might", "could"], "why": "HAVE TO also shows obligation."},
	{"q": "It's cold outside. You ___ take a jacket. (advice)", "opts": ["should", "mustn't", "can't"], "why": "SHOULD gives a friendly recommendation."},
	{"q": "I ___ call you tomorrow. (a promise)", "opts": ["will", "mustn't", "ought"], "why": "WILL is used for promises and future plans."},
	{"q": "He ___ be at home. His light is on. (almost sure)", "opts": ["must", "needn't", "would"], "why": "MUST can show a strong logical guess."},
	{"q": "Which modal verb means NOT NECESSARY?", "opts": ["needn't", "mustn't", "can't"], "why": "NEEDN'T means you don't have to."},
	{"q": "___ we go to the park? (a suggestion)", "opts": ["Shall", "Can't", "Mustn't"], "why": "SHALL WE ...? is used to make suggestions."},
	{"q": "Students ___ arrive on time. It is a school rule.", "opts": ["must", "might", "could"], "why": "MUST is for rules."},
	{"q": "When I was young, I ___ run very fast.", "opts": ["could", "must", "shall"], "why": "COULD talks about past ability."},
	{"q": "I'm not sure, but she ___ be late.", "opts": ["might", "must", "shall"], "why": "MIGHT shows a small possibility."},
	{"q": "A: ___ I borrow your pen? B: Sure!", "opts": ["Can", "Must", "Ought"], "why": "CAN I ...? asks for permission in a simple way."},
	{"q": "Which one is NOT a modal verb?", "opts": ["run", "can", "should"], "why": "RUN is a normal verb. CAN and SHOULD are modals."},
	{"q": "He ___ speak English very well.", "opts": ["can", "cans", "canning"], "why": "Modals never take -s: he can, she must."},
	{"q": "You ___ drive without a license. It is dangerous and illegal.", "opts": ["mustn't", "needn't", "might"], "why": "MUSTN'T = it is not allowed."},
	{"q": "Which modal verb is used for strong advice or duty?", "opts": ["ought to", "might", "may"], "why": "OUGHT TO is similar to SHOULD."},
]

static var _bag: Array = []


## Devuelve una pregunta sin repetir hasta agotar el banco. La respuesta correcta queda en "answer".
static func next_question() -> Dictionary:
	if _bag.is_empty():
		_bag = range(QUESTIONS.size())
		_bag.shuffle()
	var q: Dictionary = QUESTIONS[_bag.pop_back()].duplicate()
	var opts: Array = q["opts"].duplicate()
	var correct: String = opts[0]
	opts.shuffle()
	q["opts"] = opts
	q["correct"] = opts.find(correct)
	return q
