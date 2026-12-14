extends RefCounted
const NAMES=["Música","Desenho","Cozinha"]
const PROMPTS=[
["A cantiga de Cida sobe dois degraus e volta ao primeiro. Começa em dó. Toque a sequência no violão.","A voz de Téo na fita repete a nota mais alta duas vezes. Em seguida desce, um degrau por vez, até dó.","O sino da igreja toca o meio da escala. Uma nota abaixo, uma acima do meio, de volta ao meio."],
["Desenhe a casa de Rosa. A base tem quatro lados iguais. Acima, um telhado de três lados. O sol por último.","Reconstrua o rosto na ficha. Primeiro o contorno redondo. Depois o nariz de três pontas. Por fim, o crachá quadrado.","O desenho da prefeitura começa com duas janelas quadradas. Depois o relógio redondo e o telhado de três lados."],
["Prepare a massa. Comece pela farinha. A água vem antes da pitada de sal. Cida insiste que a ordem muda o sabor.","Anote a receita de Lúcia. Dissolva o sal em duas medidas de água e cubra com farinha.","Divida a última broa. Duas medidas de farinha, uma pitada de sal. A água vai no fim."]
]
const LABELS=[["Dó","Ré","Mi"],["Quadrado","Triângulo","Círculo"],["Farinha","Água","Sal"]]
const SOLUTIONS=[["0120","2210","1021"],["012","210","0021"],["012","2110","0021"]]
const CLUES=["O ritmo do telefone de Marli coincide com o relógio da praça.","Há seis metros de espaço entre a parede da Copa e o Arquivo.","O sal na receita é a letra de outra pessoa. Cida guarda duas versões."]
