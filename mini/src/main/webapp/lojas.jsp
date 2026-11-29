<%@ include file="_topo.jspf" %>
<%
    List<Loja> lojas = (List<Loja>) request.getAttribute("lojas");
    List<String[]> cidades = (List<String[]>) request.getAttribute("cidades");
%>
<h1>Lojas e saldo do caixa</h1>

<table>
  <tr><th>Id</th><th>Loja</th><th>Cidade</th><th>UF</th><th>Saldo do caixa (R$)</th></tr>
  <% if (lojas != null) { for (Loja l : lojas) { %>
  <tr>
    <td><%= l.getId() %></td>
    <td><%= esc(l.getNomeFantasia()) %></td>
    <td><%= esc(l.getCidade()) %></td>
    <td><%= esc(l.getEstado()) %></td>
    <td class="<%= l.getSaldo() >= 0 ? "receita" : "despesa" %>"><%= dinheiro(l.getSaldo()) %></td>
  </tr>
  <% } } %>
</table>

<h2>Cadastrar nova loja</h2>
<form method="post" action="<%= request.getContextPath() %>/lojas">
  <label>Nome fantasia:</label> <input type="text" name="nomeFantasia" maxlength="50" required><br>
  <label>Cidade:</label>
  <select name="cidadeId" required>
    <% if (cidades != null) { for (String[] c : cidades) { %>
      <option value="<%= c[0] %>"><%= esc(c[1]) %></option>
    <% } } %>
  </select><br>
  <button type="submit">Cadastrar</button>
</form>
</body>
</html>
