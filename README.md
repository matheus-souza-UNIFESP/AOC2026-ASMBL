# ASMBL, Wordle Multiplayer em Assembly

## 1. Apresentação

- **Nome do produto:** ASMBL
- **Integrantes:** 
  - Ícaro Cavalcante Lopes, 168778
  - Matheus de Souza Kawasaki Campos, 170344
  - Pietro Pelozato Maeda, 170342

### Objetivo
O ASMBL é o jogo Wordle, ou Termo como é conhecido no Brasil, escrito em Assembly mas com algumas novidades! Ao invés de apenas um jogador, você jogará contra um adversário. Cada jogador escolherá a palavra para seu oponente adivinhar. Também começarão com pontos que podem ser utilizados ao longo do jogo para conseguir mais informações sobre a palavra do adversário ou restringir as informações ganhas pelo mesmo.

### Funcionalidades
- Multiplayer do modo Pass&Play
- Loja de abilidades

---

## 2. Como executar

### Requisitos
- **Simulador:** MARS 4.6U
- **Arquivo principal:** `asmbl.mars`

### Passos para execução
1. Abrir o MARS.
2. Carregar asmbl.mars
3. Montar/Assemble o programa.
4. Abrir o simulador MMIO.
5. Conectá-lo ao Mars se apresentada a opção.
4. Executar o programa.

### Instruções de interação
Ao executar o programa, para manter a privacidade dos dados de cada jogador, deve-se mover a janela do MMIO de modo que a área de input não esteja visível. O jogador 1 deve digitar sua palavra secreta e passar para o jogador 2 fazer o mesmo, sem que vejam a palavra do outro. Após a entrada das palavras começa o primeiro turno do jogador 1. Em cada turno o jogador decidirá se gastará seus pontos em abilidades ou guarda-los para uso futuro. Em seguida o jogador deve dar um palpite em qual palavra ele acha que seu oponente escolheu. Em seguida receberá um feedback, letras pretas não estão na palavra, letras em amarelo estão, porém na posição errada, e letras em verde já estão na posição correta. Ganha o jogador que adivinhar a palavra primeiro.

---

## 3. Organização do código

### Principais procedimentos
| Procedimento | Responsabilidade |
|---|---|
| `turn_loop:` | Loop principal, faz a checagem de quem é o turno |
| `start_turn:` | UI do turno, seleção de opção e recepção da tentativa |
| `opt_reveal:` | Revela uma letra da palavra adversária |
| `opt_block:` | Bloqueia o próximo feedback do adversário |
| `opt_guess:` | Recebe e verifica a tentativa |
| `draw_turn_ui:` | Desenha cabeçalho, status, dica e histórico do jogador atual |

### Estruturas de dados
| Estrutura | Finalidade |
|---|---|
| `.word` | Usado para os pontos de cada jogador e flag de bloqueado |
| `.space 30` | Array utilizado para armazenar as tentativas e feedbacks passados |
| `Pilha` | Usada para armazenar registradores utilizados em funções |

### Requisitos técnicos
| Requisito | Utilidade |Localização no código |
|---|---|---|
| **Input** | Input por meio de leitura do input MMIO |752 a 866 |
| **Output** | Output do MMIO | 467 a 747 |
| **Decisões** | Escolha de jogador, opções do menu | 101, 135 |
| **Repetições** | Loop de turnos, de verificação da palavra, validação e IO, entre outros |  101, 290, 880, 634, etc |
| **Manipulação de dados** | Leitura, validação e verificação de strings e concatenação de string a array | 260, 870, 290, 922 |
| **Principais pprocedimentos** | `turn_loop:`: loop principal do jogo; `opt_reveal:`, `opt_block:`, `opt_guess:` para opções de cada turno; `p2_wins:`, `p1_wins:` e `draw:` como condições finais | 101, 144, 207, 256, 432, 441, 450 |
| **Parâmetros, retornos e pilha de registradores** | Funções auxiliares de IO, validação de entrada e concatenação de string | 467 a 954 |
| **Pilha** | Utilizada nas funções citadas acima | 467 a 954 |
| **Validação de entrada** | `validate:` | 870 |

### Quantidade de instruções MIPS
- **Total de linhas úteis de instruções MIPS:** 575

---

## 4. Testes

### Teste 1 — Funcionamento normal
- **Entradas/ações:**

  ```
  words

  games

  1
  0
  ghost

  2
  1
  0
  write

  1
  1
  gates

  0
  words
  ```

- **Resultado esperado:** 
  - Guarda `words` como palavra secreta do Player1 e `games` do Player2.
  - P1 escolhe a opção `1`, é revelada uma letra da palavra 2.
  - P1 escolhe a opção `0` e digita sua tentativa. Feedback é devolvido como `OXX+X`.
  - P2 escolhe a opção `2`, próximo feedback de P1 é bloqueado.
  - P2 escolhe a opçao `1`, é revelada uma letra da palavra 1.
  - P2 escolhe a opção `0`, e digita sua tentativa. Feedback é devolvido como `O+XXX`
  - P1 escolhe a opção `1`, é revelada outra letra da palavra 2.
  - P1 escolhe a opção `1`, é revelada mais uma letra da palavra 2.
  - P1 não possui pontos restantes, digita sua tentativa e recebe `?????` como feedback.
  - P2 escolhe a opção `0` e digita sua tentativa. Feedback é devolvido como `OOOOO`.
  - Fim de jogo, vitória do do P2.

- **Resultado observado:**
  - Código se comporta como previsto.

### Teste 2 — Entrada inválida
- **Entradas/ações:**

  ```
  Words
  words
  2game
  games
  3
  0
  word
  g4mes
  ...
  ```

- **Resultado esperado:**
  - Letras maiúsculas não são permitidas, então P1 deve ser alertado e digitar outra palavra.
  - Recebe entrada válida de P1.
  - Números também inválidos, P2 também mostra erro e pede nova palavra.
  - Recebe palavra válida de P2.
  - P1 tenta acessar opção 3, código recebe entradas até uma das opções válidas.
  - Recebe opção 0 e recebe `word` como entrada. Palavras devem ter exatamente 5 letras. Mesmo mensagem de erro anterior.
  - Números também inválidos.
  - Código procede como esperado.
- **Resultado observado:**
  - Código se comporta como previsto.

### Teste 3 — Situação limite
- **Entradas/ações:**
  - Situação limite seria ou o caso anterior ou entradas com mais de 5 caracteres.
- **Resultado esperado:**
  - Para primeiro caso mensagem de erro, para qualquer entrada acima de 5 caracteres deve ser lido apenas os primeiros 5.
- **Resultado observado:**
  - Código se comporta como previsto.

---

## 5. Vídeo

- **Link da demonstração:** O vídeo de demonstração pode ser acessado [aqui](https://drive.google.com/file/d/1abGjlMPG5cXUUmqyvV3LxK1V69Gp99cP/view?usp=drive_link).

---

## 6. Participação dos integrantes

| Integrante | Contribuições |
|---|---|
| Ícaro | Loop de turnos e feedback das tentativas |
| Matheus | Implementação do MMIO, UI e concatenação de strings |
| Pietro | Habilidades e validação de entrada |

---

## 7. Uso de IA e outras fontes

### Ferramentas de IA utilizadas
| Ferramenta | Finalidade | Como a correção foi verificada |
|---|---|---|
| ChatGPT | Explicação de como funciona o MMIO Mars | Checagem com manual MARS, testes e recursos online. |

### Outras fontes consultadas
| Fonte | Finalidade |
|---|---|
| Materiais de consulta MIPS (Classroom) | Consulta de sintaxe e instruções MIPS |
| Tutoriais de implementação do MMIO | Consulta de como funciona o IO do MMIO |
| Seção Help Mars | Consultas diversas |

---

## 8. Limitações conhecidas

- Não foram identificadas limitações à funcionalidade proposta do código. A única limitação é a impossibilidade de apagar o conteúdo da seção input do MMIO do Mars.