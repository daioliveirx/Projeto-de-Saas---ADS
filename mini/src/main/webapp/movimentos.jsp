<% String pagina = "movimentos"; %>
<%@ include file="_topo.jspf" %>
<%
    List<Loja> lojas = (List<Loja>) request.getAttribute("lojas");
    List<Departamento> dptos = (List<Departamento>) request.getAttribute("departamentos");
    List<Movimento> movimentos = (List<Movimento>) request.getAttribute("movimentos");
    Integer lojaEscolhida = (Integer) request.getAttribute("lojaEscolhida");
%>
<h1>Movimentos do caixa</h1>
<p class="apoio">Escolha a loja e lance uma receita (entra dinheiro) ou uma despesa (sai dinheiro).</p>

<section class="bloco">
  <h2>Novo movimento</h2>
  <form method="get" action="<%= ctx %>/movimentos" class="linha-escolha">
    <div class="campo">
      <label for="lojaId">Loja</label>
      <select id="lojaId" name="lojaId" onchange="this.form.submit()">
        <% if (lojaEscolhida == null) { %><option value="" selected disabled>Escolha uma loja</option><% } %>
        <% if (lojas != null) { for (Loja l : lojas) { %>
          <option value="<%= l.getId() %>" <%= (lojaEscolhida != null && lojaEscolhida == l.getId()) ? "selected" : "" %>>
            <%= esc(l.getNomeFantasia()) %> (saldo R$ <%= dinheiro(l.getSaldo()) %>)
          </option>
        <% } } %>
      </select>
    </div>
    <button class="botao sec" type="submit">Escolher loja</button>
  </form>

  <% if (lojaEscolhida != null && dptos != null) { %>
  <hr style="border:0;border-top:1px solid var(--linha);margin:20px 0;">
  <form method="post" action="<%= ctx %>/movimentos">
    <input type="hidden" name="lojaId" value="<%= lojaEscolhida %>">
    <div class="grade">
      <div class="campo">
        <label for="dptoId">Departamento</label>
        <select id="dptoId" name="dptoId" required>
          <% for (Departamento d : dptos) { %>
            <option value="<%= d.getId() %>"><%= esc(d.getNome()) %></option>
          <% } %>
        </select>
      </div>
      <div class="campo">
        <label for="op">Tipo</label>
        <select id="op" name="op" required>
          <option value="R">Receita (entra dinheiro)</option>
          <option value="D">Despesa (sai dinheiro)</option>
        </select>
      </div>
      <div class="campo">
        <label for="valor">Valor (R$)</label>
        <input type="text" id="valor" name="valor" inputmode="decimal" required placeholder="Ex.: 150,00">
      </div>
      <div class="campo">
        <label for="notaFiscal">Nota fiscal</label>
        <input type="text" id="notaFiscal" name="notaFiscal" maxlength="20">
      </div>
      <div class="campo largo">
        <label for="descricao">Descrição</label>
        <input type="text" id="descricao" name="descricao" maxlength="100">
      </div>
    </div>
    <button class="botao" type="submit">Registrar movimento</button>
  </form>
  <% } %>
</section>

<section class="bloco">
  <h2>Últimos movimentos</h2>
  <div class="rolagem">
  <table>
    <thead>
      <tr><th>Data</th><th>Loja</th><th>Departamento</th><th>NF</th><th>Descrição</th><th class="num">Valor (R$)</th></tr>
    </thead>
    <tbody>
    <% if (movimentos != null) { for (Movimento m : movimentos) { boolean receita = "R".equals(m.getOp()); %>
      <tr>
        <td><%= dataBr(m.getDataHora()) %></td>
        <td><%= esc(m.getLoja()) %></td>
        <td><%= esc(m.getDepartamento()) %></td>
        <td><%= esc(m.getNotaFiscal()) %></td>
        <td><%= esc(m.getDescricao()) %></td>
        <td class="num <%= receita ? "entrada" : "saida" %>"><%= receita ? "+" : "−" %> <%= dinheiro(m.getValor()) %></td>
      </tr>
    <% } } %>
    </tbody>
  </table>
  </div>
</section>
</main>
</body>
</html>
