extends RefCounted
# Each entry binds a room and an interactable to a dialogue or to a gameplay sequence.
const TITLES := ["O primeiro dia","Pedido de sombra","O elevador","Uma vaga em aberto","O preço de lembrar","Nível da água","Ficha funcional","Terça-feira","Terça-feira","Terça-feira","Assuntos gerais","Salvo melhor juízo"]
const ACTS := ["Estágio probatório","Diligências","Recurso","Decisão"]
const ROOMS := ["Protocolo","Copa","Arquivo Morto","TI","Recursos Humanos","Gabinete","Casa de Alex","Praça","Padaria","Rio","Papelaria","Tributação","Obras","Clube dos aposentados"]
const UNLOCK := [1,1,1,2,4,11,2,2,2,5,2,5,6,3]
const PEOPLE := {"Alex":0,"Cida":3,"Téo":4,"Vera":5,"Jurandir":6,"Marli":7,"Osvaldo":8}
const DREAM := [
["Uma nota ficou presa entre as cordas do violão. Ao afinar o ré, ouço alguém acompanhando no apartamento de cima.","Tiro de ouvido a cantiga da Copa. Na pausa, o teto responde com três batidas.","Termino a canção. Deixo dois compassos em branco para quem quiser entrar."],
["Desenho a planta da Prefeitura num guardanapo. Há um espaço entre a Copa e o Arquivo que a régua não explica.","Faço o rosto de Cida de memória. A sombra da janela desenha outra mulher a seu lado.","O desenho da praça está cheio de gente. Pela primeira vez, apareço nele também."],
["Compro farinha e tento a receita de casa. Esqueço o sal. Ainda assim, o apartamento cheira a domingo.","O cheiro da broa chama a vizinhança. Na hora de dividir, sobram duas fatias iguais.","Anoto a receita. Onde dizia “serve quatro”, escrevo “depende de quem vier”."]
]
const DAYS := [
[
[0,"Vera","Apresente-se a Vera","Vera|Pontual. Isso vai contar a seu favor no estágio probatório. Guarde este crachá.\nAlex|A foto é de outra pessoa.\nVera|Que alívio. Da última vez você demorou até o almoço pra perceber.\nAlex|Da última vez?\nVera|Da última turma. Seu antecessor deixou tudo encaminhado. A mesa é sua."],
[0,"Mesa","Abra a gaveta da mesa","Alex|Uma caneca com um anel de café seco. Uma samambaia que já teve dias melhores. E um papel dobrado em quatro.\nBilhete|NÃO CARIMBE O 0001.\nAlex|Eu também faço o zero assim. Com uma voltinha pra dentro.\nVera|Confira assinatura, data e via. Depois escolha o carimbo. Se faltar alguma coisa, devolva.\nAlex|E depois que eu carimbo?\nVera|Ele segue.\nAlex|Pra onde?\nVera|Adiante. Que pergunta bonita. Não faça de novo."],
[0,"Mesa","Confira os três primeiros pedidos","@3"],
[0,"Marli","Atenda o telefone com Marli","Marli|Protocolo, boa tarde. Sim, ainda está aqui. Um minuto.\nAlex|O telefone nem tocou.\nMarli|Se eu esperar, a pessoa desiste. É pra você.\nTelefone|… vai esfriar.\nMarli|A Copa fica no mapa. Procure a Cida antes que ela ligue de novo."],
[1,"Cida","Tome café com Cida","Cida|Com ou sem?\nAlex|Sem o quê?\nCida|Sem pressa. O de com pressa tá na garrafa azul.\nAlex|Faz tempo que ninguém me oferece isso.\nCida|Então senta. Trinta e um anos aqui e o segredo é esse. Sentar por vontade própria.\nAlex|Por um instante, a parede fica mais amarela. Havia mesmo duas folhinhas verdes naquela samambaia?"],
[1,"Téo","Conheça Téo","Téo|Regra número um. Se a impressora ligar sozinha, não leia.\nAlex|E a número dois?\nTéo|Se ler, não assine. Sou o Téo, estagiário de TI. Nove anos de experiência na função de começar.\nTéo|Separei umas peças. Pode montar o que quiser na bancada. O Arquivo tá com traça de novo."],
[1,"Bancada","Monte um equipamento","@craft"],
[0,"Mesa","Termine a pilha do expediente","@6"],
[0,"Arquivo","Examine o armário de aço","Alex|Na porta do armário está escrito ARQUIVO. Abaixo, em tinta mais nova, MORTO.\nAlex|Da última vez que olhei, a sala terminava aqui. Agora tem um corredor do outro lado.\nTéo|Se as letras sumirem, vai tomar um café. Volta quando conseguir ver direito."],
[2,"Estante","Procure a ficha solta","@fight"],
[2,"Estante","Leia o verso da ficha","Ficha|TRÂNSITO INTERNO. Expediente encerrado às 17h. Servidores dispensados em conjunto.\nAlex|Tem três nomes riscados. O meu, o da Cida e o do estagiário. O papel ainda está quente."],
[0,"Vera","Volte ao Protocolo às 16h59","@clock"]
],
[
[6,"Janela","Abra a janela","Alex|O rádio da cozinha anuncia terça-feira. No jornal de hoje, a previsão de ontem. A caneca do escritório está na pia."],
[7,"Jurandir","Encontre Jurandir no banco","Jurandir|Eu espero o elevador. Aqui ainda dá sombra. Lá dentro, nem isso.\nAlex|O prédio só tem um andar.\nJurandir|Eu sei. Minha filha pediu pra esperar aqui quando a água subiu. E se ela descer?"],
[0,"Mesa","Analise a poda e os anexos","@4"],
[7,"Banco","Confira o banco de Jurandir","@tree"],
[8,"Marli","Passe pela padaria","Marli|Quer pão de ontem? Mais barato.\nAlex|É de ontem mesmo?\nMarli|Olha, eu vi o padeiro fazendo. Da data eu não tenho certeza."],
[6,"Cama","Encerre a terça-feira","Alex|Anoto o nome de Jurandir na palma da mão. De manhã, vou saber se fiz diferença."]
],
[
[0,"Mesa","Revise as aposentadorias","@4"],
[13,"Osvaldo","Ouça Osvaldo no clube","Osvaldo|Toda quinta é meu aniversário. Eu pago o bolo e eles deixam eu escolher a idade.\nOsvaldo|O Jura vinha jogar comigo. Ficava com o seis duplo até o fim, pra ter uma coisa certa na mão."],
[0,"Jurandir","Entregue a peça de dominó","Alex|O Osvaldo mandou o seis duplo.\nJurandir|A Rosa fazia casinha com essas peças. Dava um trabalhão achar todas depois…\nVera|Só falta rubricar aqui, Jurandir. É a regularização da espera.\nProtocolo|HOMOLOGADO.\nJurandir|Atendimento por ordem de chegada.\nAlex|E a Rosa?\nJurandir|Atendimento por ordem de chegada."],
[1,"Cida","Pergunte o que houve","Cida|Agora ele vai esperar direitinho. Sem sentir falta.\nAlex|Como eu trago ele de volta?\nCida|Primeiro descubra o que fizeram com você."],
[6,"Cama","Guarde o seis duplo","Alex|A tinta na minha mão sumiu. Aperto a peça até os doze pontos ficarem na pele."]
],
[
[0,"Mesa","Faça a conferência cadastral","@4"],
[4,"Fichário","Consulte sua matrícula","RH|As duas funcionárias respondem juntas. “Segunda via só com a primeira.”\nAlex|E a primeira?\nRH|“É a que a gente recolhe pra emitir a segunda.”\nAlex|Na foto da minha ficha, Vera tem a minha idade. A matrícula é a mesma."],
[3,"Téo","Compare os registros na TI","Téo|O banco de dados usa a mesa como chave. Se você troca de pessoa, o sistema atualiza a cadeira.\nTéo|Aqui, ó. Posse, dispensa, posse. Sempre uma segunda-feira.\nAlex|E a sua efetivação?\nTéo|Vamos falar de coisa que existe."],
[2,"Estante","Recupere a folha de carbono","@fight"],
[2,"Estante","Decifre a cópia","Carbono|Ocupante anterior, Vera de Lourdes. Destino, chefia. Motivo, arquivamento a pedido.\nAlex|A assinatura por baixo da dela é idêntica à minha."],
[6,"Cama","Leve a cópia para casa","Alex|Guardo o carbono entre as páginas de um livro que nunca acabei. Eu lembrava de ter chegado mais longe."]
],
[
[0,"Mesa","Confira as guias de cobrança","@4"],
[11,"Guichê","Consulte seu saldo devedor","Guichê|Saldo devido, uma tarde de domingo. Aceitamos aniversários, cheiro de casa ou equivalente em moeda corrente.\nAlex|Quem paga esse imposto?\nGuichê|Quem insiste em lembrar."],
[9,"Margem","Siga os recibos até o rio","Alex|Os recibos boiam sem sair do lugar. Num deles, uma foto desbotada de duas meninas com uma lata de café.\nRecibo|Contribuinte, Aparecida. Dependente, Lúcia. Motivo da baixa, enchente."],
[1,"Cida","Mostre a fotografia","Cida|Guarda pra mim? Hoje eu não quero ver.\nAlex|Posso pôr num envelope.\nCida|Não lacra. Se eu mudar de ideia, quero poder abrir."],
[6,"Cama","Deixe o envelope aberto","Alex|Acordo no meio da noite com cheiro de café. Não tenho café em casa."]
],
[
[0,"Mesa","Protocole as plantas de Obras","@4"],
[12,"Portas","Meça o corredor de Obras","@doors"],
[9,"Margem","Procure a marca da cheia","Alex|Na parede do cais, uma linha dois metros acima da minha cabeça. Abaixo dela, nomes. Acima, mais nomes.\nJornal|Prefeito perde a família e abre o primeiro processo da nova sede. A tramitação começa amanhã."],
[2,"Estante","Atravesse o andar da enchente","@fight"],
[2,"Estante","Leia a via do prefeito","Prefeito|Eu, que prometi cuidar desta cidade e não pude, peço uma coisa só. Que nunca mais aconteça nada.\nAlex|É o 0001. Em vez de uma decisão, há milhares de pequenos carimbos. O último é o meu, desta manhã."],
[6,"Cama","Anote o pedido original","Alex|Tento imaginar o tamanho de uma dor que faria o mundo inteiro parecer um risco."]
],
[
[0,"Mesa","Conclua os termos de posse","@4"],
[4,"Vera","Confronte Vera no RH","Vera|Seu trabalho é impecável. Seu trabalho é impecável. Seu trabalho é… interrompível.\nAlex|Dona Vera?\nVera|Terceira gaveta. Antes que eu melhore."],
[2,"Estante","Abra a terceira gaveta","Arquivo|Alex. Posse em 6 de maio. Alex. Posse em 14 de agosto. Alex. Posse em 3 de março.\nAlex|Tem uma pilha inteira de primeiros dias. Cada ficha tem um bilhete no verso. Reconheço até onde a caneta falhou.\nBilhete|Se eu esquecer de novo, o 0001 usa a assinatura de quem ocupa a mesa. Não carimbe. Peça ajuda."],
[3,"Téo","Faça uma cópia fora do sistema","Téo|Pronto. Gravei numa fita. Não se apaga uma fita com despacho.\nAlex|E esse áudio no fim?\nTéo|Minha mãe deixando recado. Sei o número dela de cor. O rosto… tá ficando difícil."],
[6,"Cama","Dê corda no despertador","Rádio|Bom dia, São Bento. Hoje é terça-feira.\nAlex|São dez da noite."]
],
[
[8,"Marli","Visite a padaria","Marli|Caiu uma moeda. Cara. O padeiro queimou o dedo. A senhora de verde vai pedir seis pães.\nAlex|Como você sabe?\nMarli|Porque eu já devolvi essa moeda trinta e duas vezes."],
[0,"Mesa","Registre a primeira terça","@4"],
[3,"Téo","Rebobine a fita com Téo","Voz|Teodoro, não esquece o casaco. E tira o feijão do fogo.\nTéo|O nome dela é Nair. A voz continua. Por que não lembro de como era o sorriso?\nAlex|Vamos achar algo que ela tenha tocado."],
[10,"Caixa","Procure a encomenda de Nair","Papelaria|Um pacote de etiquetas bordadas. Em cada uma, o mesmo nome costurado à mão. Na última, em vez do nome, uma curva torta.\nAlex|Um sorriso."],
[6,"Cama","Guarde a etiqueta","Rádio|Bom dia, São Bento. Hoje é terça-feira.\nAlex|Deixo a fita tocando. Amanhã vou saber se ela chegou ao fim."]
],
[
[8,"Marli","Mude a manhã na padaria","Marli|Caiu uma moeda. Ca…\nAlex|Pego a moeda antes de tocar o chão. O padeiro desvia a mão. Pela primeira vez, ninguém se queima.\nMarli|Moço, a senhora de verde quer sete pães."],
[0,"Mesa","Conteste a data da circular","@4"],
[3,"Téo","Devolva a etiqueta a Téo","Téo|Ela fazia esse sorriso no fim da lista de compras. Era assim mesmo, um lado mais alto.\nTéo|Eu ia esperar me efetivarem pra visitar minha mãe. Nove anos, Alex.\nAlex|O ônibus sai às cinco e dez.\nTéo|Então hoje precisa ter cinco e dez."],
[0,"Jurandir","Diga o nome de Rosa","Jurandir|Atendimento por ordem de…\nAlex|Rosa. Seis duplo. Uma casa de dominó.\nJurandir|… chegada.\nAlex|Ele fecha a mão sobre a peça. Ouço, bem baixo, o barulho de uma casa inteira caindo."],
[6,"Cama","Prepare a terceira tentativa","Alex|Quando o rádio começa, digo o dia da semana junto com ele."]
],
[
[0,"Mesa","Leia os pedidos de reparação","@4"],
[9,"Cida","Leve Cida ao cais","Cida|A Lúcia fazia café com um pouquinho de sal. Dizia que tirava o amargo. A gente brigou por causa disso naquela manhã.\nCida|Eu passei trinta e um anos fingindo que não tinha mais nada aqui dentro. Tem hora que eu queria que fosse verdade.\nAlex|Eu trouxe o envelope.\nCida|Abre."],
[1,"Cida","Prepare duas xícaras","Cida|Pode deixar a segunda aqui, perto da janela?\nAlex|Se o pedido for aceito, ninguém perde mais ninguém.\nCida|Ninguém mais conhece ninguém também.\nCida|Amanhã eu faço café. Hoje eu vou sentir falta da minha irmã."],
[3,"Téo","Reúna as duas assinaturas","Téo|Na lei orgânica tem uma brecha. Um pedido mal formulado pode ser devolvido.\nAlex|Pra quem, se o prefeito morreu?\nTéo|O requerente é o município. Tecnicamente, todo mundo."],
[6,"Cama","Espere pela quarta-feira","Rádio|Bom dia, São Bento. Hoje é…\nAlex|O locutor começa a chorar. Depois de um minuto, ele ri."]
],
[
[0,"Mesa","Receba a pauta extraordinária","@3"],
[12,"Portas","Atravesse a fila de Obras","@fight"],
[5,"Vera","Peça a palavra","Vera|Fui eu que arquivei. Achei que, sem decisão, ninguém precisaria sofrer. Aí precisei de alguém pra manter os autos andando.\nAlex|Quantas vezes eu sentei na sua mesa?\nVera|Em todas elas você me deu bom dia. Essa é a parte que me custa."],
[5,"Pauta","Encerre a Reunião","@meeting"],
[5,"Vera","Recolha a ata","Vera|Pela primeira vez em décadas, não há assuntos gerais.\nAlex|E agora?\nVera|Agora a gente vai pra casa. O processo vai estar aqui amanhã."],
[6,"Cama","Descanse antes da decisão","Alex|Durmo sem programar o despertador. Acordo com o barulho da chuva."]
],
[
[7,"Banco","Observe a praça","Alex|Deixo a chuva molhar a manga. Um rapaz abre o guarda-chuva e espera, sem dizer nada, que a senhora ao lado entre debaixo dele."],
[1,"Cida","Tome o último café","Cida|Com ou sem?\nAlex|Sem pressa.\nCida|Aprendeu."],
[5,"Vera","Receba a chave da mesa","Vera|Tudo que eu disser daqui pra frente é, salvo melhor juízo, uma opinião.\nAlex|Então me diz uma coisa sua.\nVera|Eu detesto esse relógio."],
[5,"Pauta","Decida o Processo 0001","@final"]
]]
const FINALS := [
["Deferido","Às 16h59, o sol encontra o ângulo perfeito. A xícara nunca esfria. Cida nunca precisa lavá-la.","Téo sorri para a fotografia da mãe. O ônibus espera, com as portas abertas, para sempre.","No Protocolo, uma folha paira a dois dedos do chão. É uma tarde linda."],
["Indeferido","O ponteiro corre. O rio também. Trinta e um aniversários chegam de uma vez. Há casas que não aguentam a chuva.","Cida abre as portas da Copa. Téo perde o ônibus e, vinte minutos depois, pega o próximo.","Na segunda-feira, Alex chega tarde. Pela primeira vez, tem uma história para contar sobre o domingo."],
["Arquivado","Alex aprende a assinar sem tirar os olhos da fila. O nome de Vera some da porta. A foto permanece no crachá.","Cida deixa uma xícara do lado de fora do Gabinete. Às vezes, alguém a recolhe.","Uma pessoa nova chega ao Protocolo. Alex sorri. “Seu antecessor deixou tudo encaminhado.”"],
["Devolvido para correção","O papel passa de mão em mão. Jurandir segura uma ponta para que o vento não leve. A cidade inteira assina embaixo.","Que as coisas aconteçam. E que ninguém passe por elas sozinho.","Às 17h10, o ônibus parte. Cida leva uma garrafa de café até a margem. Alex abre a pasta. Dentro, há uma folha em branco."]
]
