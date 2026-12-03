---
name: transcrever-midia
description: >-
  Transcreve áudio (WhatsApp PTT, ogg, opus, mp3, wav) e lê o que está
  visível numa imagem anexada. Use quando o usuário mandar áudio, .ogg,
  pedir transcrição, "o que ele disse", ou quando a resposta depender do
  texto, região, erro ou recurso que aparece num screenshot. Print para
  implementar tela igual ao design é fidelidade-ui. Print para achar bug de
  layout no navegador é teste-ui-playwright. Não usar esta skill nesses casos.
---

# Transcrever áudio e ler imagem

Skill sob demanda. O áudio diz o pedido; a imagem é a evidência. Cruzar os
dois antes de responder. Responder em português, com o fato primeiro.

Não colar log do Whisper nem descrever a imagem inteira quando a pergunta
é uma só.

## Áudio

Rodar o script que está ao lado desta skill, não reinventar o comando.
No Cursor instalado o diretório é `~/.cursor/skills/transcrever-midia`.

```bash
~/.cursor/skills/transcrever-midia/scripts/transcrever.sh "<arquivo>" pt "nomes que já se sabe"
```

O terceiro argumento é um prompt curto com nomes próprios já conhecidos
(pessoa, produto, lugar). Não colocar nele a frase que se espera ouvir.

- Idioma padrão `pt`. Outro idioma: passar o código no segundo argumento.
- Modelo padrão `ggml-small.bin`. O `base` erra nome, país e empresa.
  `WHISPER_MODEL=ggml-base.bin` só para um rascunho descartável.
- A primeira execução baixa o modelo (~465 MB) para `~/.cache/whisper/`.
- No CPU, um áudio de um minuto com o `small` leva vários minutos. Não
  matar o processo no primeiro minuto sem saída.
- Se a transcrição sair trocada num nome que muda a resposta, refazer com
  o `small` antes de responder. Não afirmar nome próprio que o texto não
  sustentou.

O script já trata o que quebra fora dele:

| Falha | Causa | O que o script faz |
|-------|--------|--------------------|
| `failed to read audio data` em `.ogg` | PTT do WhatsApp é Opus; o decoder do `whisper-cli` não abre | Converte para wav 16 kHz mono (`ffmpeg` ou `scripts/ogg_para_wav.py`) |
| `GGML_ASSERT(buffer)` | GPU/Metal dentro do sandbox | Roda com `-ng` (CPU) |
| `whisper-cli` ausente | sem whisper.cpp | Mensagem: `brew install whisper-cpp` |
| `No module named av` | sem PyAV e sem ffmpeg | Mensagem: `python3 -m pip install --user av` |

Flags fixas do script: `-ng -t 8 -bs 1 -bo 1 -l <idioma> -nt`. Não usar
modelo `*.en` em áudio em português.

Entregar o que a pessoa pediu, com a frase do áudio que sustenta a
resposta. Separar o que ficou ininteligível do que ficou claro.

## Imagem

1. Ler o arquivo com a ferramenta de leitura de imagem. O anexo do chat já
   está em disco; usar esse caminho.
2. Extrair só o que responde a pergunta: texto visível, região, nomes,
   estados, números.
3. Menu, popup ou coluna coberta: dizer que aquele campo não está visível.
   Não completar o valor.
4. Console (nuvem, banco, erro): país, região e recurso saem do que está
   selecionado na tela.

## Os dois juntos

Se o áudio pergunta um dado e a imagem mostra a tela onde ele está, a
resposta cita os dois. Se a imagem não mostra o dado (coluna coberta, outra
região), dizer o que dá para afirmar e o que ficou de fora.

## Não fazer

- Não gravar áudio nem imagem de terceiros dentro desta skill nem no
  repositório do produto.
- Não usar a transcrição crua, com tempos e log de backend, como resposta.
- Não tratar print de layout/Figma como pedido desta skill. Quem implementa
  tela igual ao design é `fidelidade-ui`. Quem tira print no navegador para
  achar botão vazando ou overflow é `teste-ui-playwright`.
