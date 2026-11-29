<%@ include file="_topo.jspf" %>
<%
    List<Loja> lojas = (List<Loja>) request.getAttribute("lojas");
    List<Departamento> dptos = (List<Departamento>) request.getAttribute("departamentos");
    List<Movimento> movimentos = (List<Movimento>) request.getAttribute("movimentos");
    Integer lojaEscolhida = (Integer) request.getAttribute("lojaEscolhida");
%>
<h1>Movimentos do caixa</h1>

<h2>1) Escolha a loja</h2>
<form method="get" action="<%= request.getContextPath() %>/movimentos">
  <label>Loja:</label>
  <select name="lojaId">
    <% if (lojas != null) { for (Loja l : lojas) { %>
      <option value="<%= l.getId() %>" <%= (lojaEscolhida != null && lojaEscolhida == l.getId()) ? "selected" : "" %>>
        <%= esc(l.getNomeFantasia()) %> (saldo R$ <%= dinheiro(l.getSaldo()) %>)
      </option>
    <% } } %>
  </select>
  <button type="submit">Escolher</button>
</form>

<% if (lojaEscolhida != null && dptos != null) { %>
<h2>2) Registrar movimento</h2>
<form method="post" action="<%= request.getContextPath() %>/movimentos">
  <input type="hidden" name="lojaId" value="<%= lojaEscolhida %>">
  <label>Departamento:</label>
  <select name="dptoId" required>
    <% for (Departamento d : dptos) { %>
      <option value="<%= d.getId() %>"><%= esc(d.getNome()) %></option>
    <% } %>
  </select><br>
  <label>Tipo:</label>
  <select name="op" required>
    <option value="R">Receita (entra dinheiro)</option>
    <option value="D">Despesa (sai dinheiro)</option>
  </select><br>
  <label>Nota fiscal:</label> <input type="text" name="notaFiscal" maxlength="20"><br>
  <label>Descricao:</label> <input type="text" name="descricao" maxlength="100"><br>
  <label>Valor (R$):</label> <input type="text" name="valor" required placeholder="ex: 150,00"><br>
  <button type="submit">Registrar</button>
</form>
<% } %>

<h2>Ultimos movimentos</h2>
<table>
  <tr><th>Data</th><th>Loja</th><th>Depto</th><th>NF</th><th>Tipo</th><th>Descricao</th><th>Valor (R$)</th></tr>
  <% if (movimentos != null) { for (Movimento m : movimentos) { %>
  <tr>
    <td><%= esc(m.getDataHora()) %></td>
    <td><%= esc(m.getLoja()) %></td>
    <td><%= esc(m.getDepartamento()) %></td>
    <td><%= esc(m.getNotaFiscal()) %></td>
    <td class="<%= "R".equals(m.getOp()) ? "receita" : "despesa" %>"><%= "R".equals(m.getOp()) ? "Receita" : "Despesa" %></td>
    <td><%= esc(m.getDescricao()) %></td>
    <td><%= dinheiro(m.getValor()) %></td>
  </tr>
  <% } } %>
</table>
</body>
</html>
