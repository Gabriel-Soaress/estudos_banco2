**LISTA DE EXERCÍCIOS**

*Triggers, Views e Oracle PL/SQL | Banco TRE_*

**Questão 1. Coerência de datas e conclusão no ciclo de vida das metas**

Crie um trigger para a tabela `TRE_META` que, em operações de inserção ou atualização, impeça a gravação com mensagem de erro personalizada caso a `DATA_ALVO` informada seja anterior à `DATA_CRIACAO`, caso `STATUS` seja `'CONCLUIDA'` com `DATA_CONCLUSAO` nula ou anterior à `DATA_CRIACAO`, ou caso `STATUS` seja `'ATIVA'` ou `'CANCELADA'` com `DATA_CONCLUSAO` preenchida.

**Questão 2. Validação de data e duração no registro de treinos**

Crie um trigger para a tabela `TRE_TREINO` que, em operações de inserção ou atualização, impeça a gravação caso a `DATA_TREINO` seja posterior à data atual do sistema (desconsiderando o horário) ou caso `DURACAO_MINUTO` esteja preenchida com valor menor que `10` ou maior que `300` minutos. Se `DURACAO_MINUTO` for nula (`NULL`) ou se uma atualização alterar apenas `OBSERVACOES` em um treino com data válida, a operação deve ser permitida normalmente.

**Questão 3. Isolamento de exercícios customizados nos treinos**

No banco `TRE_`, registros de `TRE_EXERCICIO` com `ID_USUARIO` nulo são exercícios globais (disponíveis para todos), enquanto registros com `ID_USUARIO` preenchido são exercícios customizados daquele usuário. Crie um trigger que, ao inserir ou atualizar um registro em `TRE_ITEM_TREINO`, impeça a operação caso o exercício escolhido seja customizado e pertença a um usuário diferente do dono do treino correspondente em `TRE_TREINO`. Exercícios globais podem ser vinculados normalmente a qualquer treino.

**Questão 4. Proteção de séries correspondentes a recordes homologados**

Crie um trigger que impeça a exclusão de um registro em `TRE_SERIE`, bem como qualquer atualização que reduza o valor da coluna `CARGA`, quando existir em `TRE_RECORD` um recorde para o mesmo usuário do treino, mesmo exercício do item de treino, na mesma data do treino (desconsiderando o horário) e com `CARGA_RECORD` igual à carga anterior da série. Atualizações que aumentem a `CARGA` ou alterem apenas outras colunas da série, como `REPETICOES`, devem continuar permitidas.

**Questão 5. Aderência de metas ativas ao histórico de recordes e à propriedade do exercício**

Crie um trigger para a tabela `TRE_META` que impeça a inserção de uma meta com `STATUS = 'ATIVA'`, bem como qualquer atualização que altere `STATUS` para `'ATIVA'` ou modifique `CARGA_ALVO`, `ID_EXERCICIO` ou `ID_USUARIO` de uma meta que permaneça ativa, caso o exercício seja customizado de outro usuário ou caso `CARGA_ALVO` seja menor ou igual ao maior `CARGA_RECORD` daquele usuário nesse exercício em `TRE_RECORD` (se não houver recorde, impeça apenas se `CARGA_ALVO` for menor ou igual a zero). Atualizações que não alterem esses campos ou que gravem a meta como `'CONCLUIDA'` ou `'CANCELADA'` não devem ser impedidas pela comparação de carga.

**Questão 6. Limite diário de sessões de treino por usuário**

Crie um trigger que impeça que um mesmo usuário tenha mais de 2 sessões registradas na mesma data (desconsiderando o horário de `DATA_TREINO`) na tabela `TRE_TREINO`, validando tanto a inserção de novos treinos quanto atualizações que alterem `DATA_TREINO` ou `ID_USUARIO`. Atualizações em `DURACAO_MINUTO` ou `OBSERVACOES` de um treino pertencente a um dia que já possua 2 sessões devem continuar permitidas.

**Questão 7. Progressão cronológica estrita no histórico de recordes**

Crie um trigger para a tabela `TRE_RECORD` que, em inserções ou atualizações, impeça a operação para um mesmo `ID_USUARIO` e `ID_EXERCICIO` caso já exista outro recorde na mesma data (desconsiderando o horário de `DATA_RECORD`), caso `CARGA_RECORD` não seja estritamente maior que o maior recorde registrado em datas anteriores, ou caso `CARGA_RECORD` não seja estritamente menor que o menor recorde registrado em datas posteriores, desconsiderando o próprio registro em atualizações.

**Questão 8. Unicidade de ordem e exclusão segura de itens de treino**

Crie um trigger para controlar inserções, atualizações e exclusões em `TRE_ITEM_TREINO` impedindo que existam dois itens com a mesma `ORDEM` dentro de um mesmo `ID_TREINO` (sem comparar o registro consigo mesmo em atualizações) e impedindo que uma exclusão ou troca de `ID_TREINO` deixe um treino sem nenhum exercício vinculado. Quando a exclusão de um item de treino for permitida, todas as séries associadas a ele em `TRE_SERIE` deverão ser excluídas antes da remoção do item.

**Questão 9. Relatório de progresso das metas ativas de um usuário**

Desenvolva uma rotina PL/SQL que receba um `COD_USUARIO` e exiba na saída padrão todas as metas com `STATUS = 'ATIVA'` desse usuário, ordenadas pela `DATA_ALVO` mais próxima. Para cada meta, exiba `COD_META`, o nome do exercício em `TRE_EXERCICIO`, a `CARGA_ALVO`, o maior `CARGA_RECORD` atual do usuário nesse exercício em `TRE_RECORD` (ou `0` se não houver) e quanto falta para atingir a meta (ou `0` se o recorde já tiver atingido ou superado `CARGA_ALVO`). Ao final, exiba a quantidade total de metas ativas; se o usuário não existir, informe que não foi encontrado, e se existir sem metas ativas, informe a ausência de metas ativas.

**Questão 10. Relatório hierárquico de volume por grupo muscular em um período**

Desenvolva uma rotina PL/SQL que receba uma data inicial e uma data final e exiba na saída padrão todos os grupos musculares de `TRE_GRUPOMUSCULAR`. Abaixo de cada grupo, liste os exercícios dele executados em treinos cuja `DATA_TREINO` esteja no período (inclusive, desconsiderando o horário), mostrando o nome do exercício, a quantidade total de séries e o volume total movimentado (soma de `CARGA * REPETICOES` em `TRE_SERIE`). Se um grupo não tiver exercícios no período, exiba uma mensagem informativa abaixo dele; ao final, apresente o volume geral consolidado do período. Caso a data inicial seja maior que a data final, interrompa a execução com erro personalizado.
