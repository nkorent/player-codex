local _, ns = ...
if not (ns.Locale and ns.Locale.code == "ptBR") then return end

-- Portuguese (ptBR). Terms follow Blizzard's Brazilian client (docs/localization/glossary.md).
-- Plural keys: { one = 0, 1; other = 2, 3, ... }. Form of address: "você"; "%s atrás" as
-- RECENT_ALLY_INTERACTION_TIME_FORMAT; "Exibir" for Show.
ns.Locale.register("ptBR", {
  ["%d %s %d@@a date: day, short month name and year"] = "%d de %s de %d",
  ["%d %s@@a date: day and short month name"] = "%d de %s",
  ["%d days ago"] = { one = "%d dia atrás", other = "%d dias atrás" },
  ["%d duplicates will be skipped."] = {
    one = "%d duplicata será ignorada.",
    other = "%d duplicatas serão ignoradas.",
  },
  ["%d from other players will be skipped."] = {
    one = "%d nota de outro jogador será ignorada.",
    other = "%d notas de outros jogadores serão ignoradas.",
  },
  ["%d ignored players without a note will be skipped."] = {
    one = "%d jogador ignorado sem nota será deixado de fora.",
    other = "%d jogadores ignorados sem nota serão deixados de fora.",
  },
  ["%d notes"] = { one = "%d nota", other = "%d notas" },
  ["%d notes found in %s"] = { one = "%d nota encontrada no %s", other = "%d notas encontradas no %s" },
  ["%d unreadable entries will be skipped."] = {
    one = "%d entrada ilegível será ignorada.",
    other = "%d entradas ilegíveis serão ignoradas.",
  },
  ["%d weeks ago"] = { one = "%d semana atrás", other = "%d semanas atrás" },
  ["%d will be imported."] = { one = "%d nota será importada.", other = "%d notas serão importadas." },
  -- 1.3.0 (TASK-053): the conflict rule and its pages
  ["%d you rate better: you choose."] = { one = "%d que você avalia melhor: você escolhe.", other = "%d que você avalia melhor: você escolhe." },
  ["You:"] = "Você:",
  ["%s:"] = "%s:",
  ["Keep mine"] = "Manter a minha",
  ["Take theirs"] = "Usar a dele",
  ["Rating"] = "Avaliação",
  ["Skip all"] = "Pular todos",
  -- 1.3.0 (TASK-053): the sender's share line
  ["%s declined."] = "%s recusou.",
  ["No answer from %s."] = "Sem resposta de %s.",
  ["No answer from your party."] = "Sem resposta do seu grupo.",
  ["Offered to %s."] = "Oferecido a %s.",
  ["Offered to your party."] = "Oferecido ao seu grupo.",
  ["Shared with %s."] = "Compartilhado com %s.",
  ["Sharing stopped: %s is offline."] = "Compartilhamento interrompido: %s se desconectou.",
  ["Sharing with %s: %d / %d"] = "Compartilhando com %s: %d / %d",
  -- 1.3.0 (TASK-053): the toggle and the news
  ["Accept shared notes"] =
    "Aceitar notas compartilhadas",
  ["Share your notes"] =
    "Compartilhe suas notas",
  ["In the list of notes, Share… sends the notes shown to your party or a player. They choose to take them; a player they rate better is theirs to decide."] =
    "Na lista de notas, Compartilhar… envia as notas exibidas para o seu grupo ou para um jogador. Eles escolhem se aceitam; um jogador que eles avaliam melhor fica a critério deles.",
  ["Imports ask first"] =
    "Importações perguntam antes",
  ["When an import rates a player worse than you do, it asks you, one player at a time."] =
    "Quando uma importação avalia um jogador pior do que você, ela pergunta a você, um jogador por vez.",
  -- 1.3.1 (TASK-054): the news
  ["See what comes in"] =
    "Veja o que chega",
  ["Before an import or a shared list saves anything, a window lists every note it brings, with Cancel and Import."] =
    "Antes que uma importação ou uma lista compartilhada salve algo, uma janela mostra cada nota que ela traz, com Cancelar e Importar.",
  ["Quiet for rated players"] =
    "Silêncio para jogadores avaliados",
  ["When a player you already have a note on leaves your party, no line in chat asks to rate them."] =
    "Quando um jogador sobre quem você já tem uma nota sai do seu grupo, nenhuma linha no bate-papo pede que você o avalie.",
  -- 1.3.1 (TASK-054): the party you leave, its line, card heading and news
  ["You left your party. Do you want to rate them?"] =
    "Você saiu do seu grupo. Deseja avaliar os jogadores?",
  ["Rate the players from your party?"] =
    "Avaliar os jogadores do seu grupo?",
  ["Rate the whole party"] =
    "Avalie o grupo inteiro",
  ["When you leave a party, one line in chat asks to rate it, and [Rate] opens a card with everyone who was in it."] =
    "Quando você sai de um grupo, uma linha no bate-papo pede que você o avalie, e [Avaliar] abre um cartão com todos que estavam nele.",
  -- 1.3.0 (TASK-053): Share..., its popups and the received lists
  ["Share…"] = "Compartilhar…",
  ["Share"] = "Compartilhar",
  ["Party"] = "Grupo",
  ["A player…"] = "Um jogador…",
  ["Not in a party."] = "Você não está em um grupo.",
  ["No notes to share."] = "Nenhuma nota para compartilhar.",
  ["Only the first 500 are shared."] = "Só as 500 primeiras são compartilhadas.",
  ["All notes"] = "Todas as notas",
  ["Delete these"] = "Excluir estas",
  ["View"] = "Ver",
  ["Decline"] = "Recusar",
  ["Receiving notes from %s…"] = "Recebendo notas de %s…",
  ["%s stopped sharing."] = "%s parou de compartilhar.",
  ["Found %d notes from %s."] = { one = "%d nota encontrada de %s.", other = "%d notas encontradas de %s." },
  ["Share %d notes with which player?"] = { one = "Compartilhar %d nota com qual jogador?", other = "Compartilhar %d notas com qual jogador?" },
  ["%s shares %d notes with you."] = { one = "%s compartilha %d nota com você.", other = "%s compartilha %d notas com você." },
  ["Delete the %d notes you received from %s on %s?"] = { one = "Excluir a %1$d nota que você recebeu de %2$s em %3$s?", other = "Excluir as %1$d notas que você recebeu de %2$s em %3$s?" },
  ["Share %d notes with:"] = { one = "Compartilhar %d nota com:", other = "Compartilhar %d notas com:" },
  ["%s, %s: %d notes"] = { one = "%s, %s: %d nota", other = "%s, %s: %d notas" },
  ["%d you already have will be skipped."] = {
    one = "%d nota que você já tem será ignorada.",
    other = "%d notas que você já tem serão ignoradas.",
  },
  ["%dd ago"] = { one = "%d d atrás", other = "%d d atrás" },
  ["%dw ago"] = { one = "%d sem. atrás", other = "%d sem. atrás" },
  ["%s %s: print the addon's state for a bug report"] =
    "%s %s: exibe o estado do AddOn para um relatório de erro",
  ["%s %s: show the tour again"] = "%s %s: exibe o guia de novo",
  ["%s <name>: open your note on that character"] = "%s <nome>: abre sua nota sobre esse personagem",
  ["%s adapter off: %s is missing"] = "Adaptador do %s desativado: %s ausente",
  ["%s isn't available on this version of the game."] = "O %s não está disponível nesta versão do jogo.",
  ["%s isn't loaded. Enable it in the AddOns list, type /reload, then import."] =
    "O %s não está carregado. Ative-o na lista de AddOns, digite /reload e depois importe.",
  ["%s: open your codex"] = "%s: abre seu códice",
  ["%s:@@a slash reply's prefix: the addon name, then a colon"] = "%s:",
  ["(no surname)"] = "(sem sobrenome)",
  ["(unreadable)"] = "(ilegível)",
  ["Active"] = "Ativo",
  ["Adapters: %s"] = "Adaptadores: %s",
  ["Added %s"] = "Adicionada: %s",
  ["Apr@@short month name"] = "abr.",
  ["At least one of icon or word stays on."] = "O ícone ou a palavra sempre fica visível.",
  ["Aug@@short month name"] = "ago.",
  ["Bad@@rating word"] = "Ruim",
  ["Cancel"] = "Cancelar",
  ["Chat locked (cached): %s"] = "Bate-papo bloqueado (em cache): %s",
  ["Chat ratings paused: %s. Back when it ends."] = "Avaliações do bate-papo pausadas: %s. Voltam quando terminar.",
  ["Chattynator is loaded without its hyperlink frame: no note on hover there"] =
    "O Chattynator está carregado sem o quadro de hiperlinks: lá não aparece nota ao passar o cursor",
  ["Client: %s (build %s, interface %s)"] = "Cliente: %s (compilação %s, interface %s)",
  ["Codex Note"] = "Nota do códice",
  ["Commands:"] = "Comandos:",
  ["Copy notes and ratings from another notes addon. A player you already have in Player Codex keeps your note, unless the addon rates them worse: then it asks you."] =
    "Copie notas e avaliações de outro AddOn de notas. Um jogador que você já tem no Player Codex mantém a sua nota, a menos que o AddOn o avalie pior: aí ele pergunta a você.",
  ["Dec@@short month name"] = "dez.",
  ["Delete"] = "Excluir",
  ["Delete note"] = "Excluir nota",
  ["Delete your note on %s?"] = "Excluir sua nota sobre %s?",
  ["Discard"] = "Descartar",
  ["Discard your unsaved changes to %s?"] = "Descartar suas alterações não salvas de %s?",
  ["Don't get fooled twice."] = "Não caia na mesma duas vezes.",
  ["Edit Codex Note"] = "Editar nota do códice",
  ["Feb@@short month name"] = "fev.",
  ["Found %d notes in %s."] = { one = "%d nota encontrada no %s.", other = "%d notas encontradas no %s." },
  ["Full name unavailable here. Player Codex needs the full first and last name."] =
    "Nome completo indisponível aqui. O Player Codex precisa do nome e do sobrenome.",
  ["Good / Neutral / Bad"] = "Bom / Neutro / Ruim",
  ["Good@@rating word"] = "Bom",
  ["Hidden names"] = "Nomes ocultos",
  ["How ratings look"] = "Aparência das avaliações",
  ["Import"] = "Importar",
  ["Import from"] = "Importar de",
  ["Import from %s"] = "Importar do %s",
  ["Import from other addons"] = "Importar de outros AddOns",
  ["Imported %d notes."] = { one = "%d nota importada.", other = "%d notas importadas." },
  ["Jan@@short month name"] = "jan.",
  ["Jul@@short month name"] = "jul.",
  ["Jun@@short month name"] = "jun.",
  ["Keep editing"] = "Continuar editando",
  ["Level %d"] = "Nível %d",
  ["Mar@@short month name"] = "mar.",
  ["May@@short month name"] = "mai.",
  ["My own words"] = "Minhas próprias palavras",
  ["Mythic+ dungeon"] = "masmorra Mítica+",
  ["Negative"] = "Negativo",
  ["Neutral"] = "Neutro",
  ["Neutral@@rating word"] = "Neutro",
  ["Next"] = "Próximo",
  ["Next time they whisper you “inv”, you'll already know."] =
    "Da próxima vez que sussurrarem “inv” para você, você já vai saber.",
  ["No notes match your search."] = "Nenhuma nota corresponde à sua busca.",
  ["Not available during this match. The player's name is hidden by Blizzard until the match ends."] =
    "Indisponível durante esta partida. A Blizzard oculta o nome do jogador até o fim da partida.",
  ["Note"] = "Nota",
  ["Notes:"] = "Observações:",
  ["Nothing new to import."] = "Nada novo para importar.",
  ["Nothing new to import. All %d notes are already in your codex."] = {
    one = "Nada novo para importar. %d nota já está no seu códice.",
    other = "Nada novo para importar. Todas as %d notas já estão no seu códice.",
  },
  ["Nov@@short month name"] = "nov.",
  ["Oct@@short month name"] = "out.",
  ["Okay"] = "Ok",
  ["Options"] = "Opções",
  ["Paused during combat. Back when it ends."] = "Pausado durante o combate. Volta quando terminar.",
  ["Paused while Blizzard restricts addons."] = "Pausado enquanto a Blizzard restringe os AddOns.",
  ["Paused while Blizzard restricts addons. Back when it ends."] =
    "Pausado enquanto a Blizzard restringe os AddOns. Volta quando terminar.",
  ["Paused: %s"] = "Pausado: %s",
  ["Player Codex"] = "Player Codex",
  ["Player Codex debug"] = "Player Codex – depuração",
  ["Positive"] = "Positivo",
  ["PvP match"] = "partida JxJ",
  ["Recent errors: %s"] = "Erros recentes: %s",
  ["Restrictions: %s"] = "Restrições: %s",
  ["Right-click any player, on their portrait or their name in chat, and choose %s."] =
    "Clique com o botão direito em um jogador, no retrato ou no nome dele no bate-papo, e selecione %s.",
  ["Save"] = "Salvar",
  ["Saved notes come from another client (%s); kept as they are"] =
    "As notas salvas vêm de outro cliente (%s); mantidas como estão",
  ["Search notes"] = "Procurar notas",
  ["Secret restrictions: %s"] = "Restrições secretas: %s",
  ["Sep@@short month name"] = "set.",
  ["Show icon"] = "Exibir ícone",
  ["Show notes in player tooltips"] = "Exibir notas nas dicas de jogadores",
  ["Show notes in the Group Finder"] = "Exibir notas no Localizador de Grupos",
  ["Show ratings in chat"] = "Exibir avaliações no bate-papo",
  ["Show ratings in player lists"] = "Exibir avaliações nas listas de jogadores",
  ["Show the minimap button"] = "Exibir o botão do minimapa",
  ["Click: settings"] = "Clique: configurações",
  ["Right-click: all notes"] = "Clique direito: todas as notas",
  ["Drag: move"] = "Arrastar: mover",
  -- 1.1.0 (TASK-047): the practice tour and the minimap button
  ["Write a note"] = "Escreva uma nota",
  ["Right-click any player and choose Codex Note. It works on names in chat, on portraits and in player lists. Try it here: click Codex Note."] =
    "Clique com o botão direito em qualquer jogador e escolha Nota do códice. Funciona nos nomes do bate-papo, nos retratos e nas listas de jogadores. Experimente aqui: clique em Nota do códice.",
  ["Rate them"] = "Avalie",
  ["Pick how you rate this player: positive, neutral or negative."] =
    "Escolha como você avalia este jogador: positivo, neutro ou negativo.",
  ["Add your note"] = "Adicione sua nota",
  ["Write what you want to remember about them."] = "Escreva o que você quer lembrar sobre ele.",
  ["Save it"] = "Salve",
  ["Click Save to keep the note. This one is practice, so nothing is kept."] =
    "Clique em Salvar para guardar a nota. Isto é só um treino, então nada é guardado.",
  ["See it later"] = "Reconheça depois",
  ["Your rating shows next to their name in chat, in tooltips, in the Group Finder and in player lists. Hover the name to read your note. In PvP matches, ratings pause until the match ends."] =
    "Sua avaliação aparece ao lado do nome no bate-papo, nas dicas, no Localizador de Grupos e nas listas de jogadores. Passe o cursor sobre o nome para ler sua nota. Em partidas JxJ, as avaliações pausam até o fim da partida.",
  ["Minimap button"] = "Botão do minimapa",
  ["Click it to open the settings. Right-click it to see all your notes. Drag it to move it."] =
    "Clique para abrir as configurações. Clique com o botão direito para ver todas as suas notas. Arraste para movê-lo.",
  ["All your notes"] = "Todas as suas notas",
  ["Every note in one place. Search by name and filter by rating. Type /charactercodex to open it any time."] =
    "Todas as notas em um só lugar. Busque por nome e filtre por avaliação. Digite /charactercodex para abri-las a qualquer momento.",
  ["Settings"] = "Configurações",
  ["Choose how ratings look, show or hide the minimap button, and import notes from other addons. Find this page under Options > AddOns > Player Codex."] =
    "Escolha como as avaliações aparecem, mostre ou oculte o botão do minimapa e importe notas de outros addons. Esta página fica em Opções > AddOns > Player Codex.",
  ["Close your note window to continue."] = "Feche sua janela de nota para continuar.",
  ["Step %d of %d"] = "Passo %d de %d",
  ["Back"] = "Voltar",
  ["Done"] = "Concluir",
  ["Not now"] = "Agora não",
  ["Whisper"] = "Sussurrar",
  ["Invite"] = "Convidar",
  ["A clearer tour"] = "Um guia mais claro",
  ["Step by step, with Back and Next. It opens each window for you. Show the tour below, or in Options."] =
    "Passo a passo, com Voltar e Próximo. Ele abre cada janela para você. Inicie abaixo ou nas Opções.",
  ["Click it for the settings, right-click it for all your notes. You can hide it in Options."] =
    "Clique para as configurações, botão direito para todas as suas notas. Você pode ocultá-lo nas Opções.",
  ["Save on the right"] = "Salvar à direita",
  ["In the note window, Save is now on the far right and Cancel left of it. Cancel closes without saving."] =
    "Na janela de nota, Salvar agora fica na extrema direita e Cancelar à esquerda dele. Cancelar fecha sem salvar.",
  ["Addon list on the minimap"] = "Lista de AddOns no minimapa",
  ["Player Codex is also listed behind the small button with a number at the minimap's top right. Addons that gather minimap buttons now take its button too."] =
    "O Player Codex também aparece na lista do pequeno botão com um número no canto superior direito do minimapa. AddOns que reúnem os botões do minimapa agora também pegam o botão dele.",
  ["No lost notes"] = "Nenhuma nota perdida",
  ["Closing a note with unsaved changes now asks first, so a misclick on Cancel loses nothing."] =
    "Fechar uma nota com alterações não salvas agora pergunta antes. Um clique errado em Cancelar não perde mais nada.",
  -- 1.2.0 (TASK-051): its news
  ["Rate your group"] = "Avalie seu grupo",
  ["When someone leaves your party after 5 minutes, or you remove them, a line in chat asks if you want to rate them. Turn it off in Options."] =
    "Quando alguém sai do seu grupo após 5 minutos, ou você o expulsa, uma linha no bate-papo pergunta se você quer avaliá-lo. Você pode desativar isso nas Opções.",
  -- 1.2.1 (TASK-052): its news
  ["Rate with Save"] = "Avaliar e salvar",
  ["[Rate] for one player opens the note window. For several, pick each rating, then click Save."] =
    "[Avaliar] para um só jogador abre a janela de nota. Para vários, escolha cada avaliação e depois clique em Salvar.",
  -- 1.2.0 (TASK-051): the rate line in chat
  ["%s left your party. Do you want to rate them?"] =
    "%s saiu do seu grupo. Deseja avaliar este personagem?",
  ["Rate"] = "Avaliar",
  -- the rate card
  ["Rate the players who left your group?"] =
    "Avaliar os jogadores que saíram do seu grupo?",
  -- the rate line's setting
  ["Ask to rate players who leave your group"] = "Sugerir avaliar jogadores que saem do seu grupo",
  ["Show the tour"] = "Exibir o guia",
  ["Show word"] = "Exibir palavra",
  ["Skipped %d."] = { one = "%d ignorada.", other = "%d ignoradas." },
  ["Standing"] = "Avaliação",
  ["Start tour"] = "Iniciar o guia",
  ["Status"] = "Status",
  ["Stayed after the dungeon to help finish my quest."] =
    "Ficou depois da masmorra para me ajudar a terminar minha missão.",
  ["To import from other addons, they need to be active in the game during the import."] =
    "Para importar de outros AddOns, eles precisam estar ativos no jogo durante a importação.",
  ["Took the caster ring as a rogue. Never group again."] =
    "Pegou o anel de lançador de feitiços jogando de ladino. Nunca mais em grupo.",
  ["Turn on Show word to choose the words."] = "Ative “Exibir palavra” para escolher as palavras.",
  ["Turn on a status filter to see notes."] = "Ative um filtro de status para ver notas.",
  ["Use the full name, for example /charactercodex Thrall Doomhammer."] =
    "Use o nome completo, por exemplo /charactercodex Thrall Doomhammer.",
  ["What should you remember about them?"] = "O que você quer lembrar sobre este jogador?",
  ["%s %s: show what's new"] = "%s %s: exibe as novidades",
  ["A short tour"] = "Um guia rápido",
  ["Group Finder"] = "Localizador de Grupos",
  ["Ratings during PvP"] = "Avaliações em JxJ",
  ["In PvP matches and while Blizzard restricts addons, ratings in chat and in the lists pause and come back when it ends. Your notes stay, and Codex Note still works."] =
    "Em partidas JxJ e enquanto a Blizzard restringe os AddOns, as avaliações no bate-papo e nas listas pausam e voltam quando isso terminar. Suas notas continuam, e Nota do códice segue funcionando.",
  -- TASK-043: 1.0.0's fifth news item (its title reuses "Import from other addons")
  ["iWillRemember, Global Ignore List, Blacklist Warden and Personal Player Notes: Options > AddOns > Player Codex > Import from."] =
    "iWillRemember, Global Ignore List, Blacklist Warden e Personal Player Notes: Opções > AddOns > Player Codex > Importar de.",
  ["Paused in battlegrounds and arenas. Back when you leave."] =
    "Pausado em campos de batalha e na arena. Volta quando você sair.",
  ["New to Player Codex, or want a refresher? /charactercodex tour, or Show the tour in Options."] =
    "Novo no Player Codex ou quer relembrar? /charactercodex tour, ou Exibir o guia em Opções.",
  ["Player lists"] = "Listas de jogadores",
  ["Ratings now show in /who, Recent Allies and your guild's member list too. Hover a name to read your note."] =
    "Agora as avaliações também aparecem em /who, em Aliados recentes e na lista de integrantes da sua guilda. Passe o cursor sobre um nome para ler sua nota.",
  ["Version %s"] = "Versão %s",
  ["What's new in Player Codex"] = "Novidades do Player Codex",
  ["Your ratings show next to names in the Group Finder; hover a name for your note. Right-click a group or an applicant and choose Codex Note."] =
    "Suas avaliações aparecem ao lado dos nomes no Localizador de Grupos; passe o cursor sobre um nome para ver sua nota. Clique com o botão direito em um grupo ou em um candidato e selecione Nota do códice.",
  ["Your codex is empty"] = "Seu códice está vazio",
  ["and %d more"] = { one = "e mais %d", other = "e mais %d" },
  ["boss encounter"] = "luta com o chefão",
  ["chat lockdown"] = "bloqueio do bate-papo",
  ["edited %s"] = "editada: %s",
  ["edited %s@@chat hover: when the note was last changed (today, 3 days ago, 21 Nov)"] = "editada: %s",
  ["leader"] = "líder",
  ["no"] = "não",
  ["none"] = "nenhum",
  ["off"] = "inativa",
  ["on"] = "ativa",
  ["restricted area"] = "área restrita",
  ["today"] = "hoje",
  ["unknown"] = "desconhecido",
  ["yes"] = "sim",
})
