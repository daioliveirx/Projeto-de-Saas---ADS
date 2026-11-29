package br.impacta.mini.controller;

import br.impacta.mini.dao.LojaDao;
import br.impacta.mini.dao.MovimentoDao;
import br.impacta.mini.model.Movimento;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/** CONTROLLER dos movimentos (Receita / Despesa). */
@WebServlet("/movimentos")
public class MovimentoServlet extends HttpServlet {

    private final LojaDao lojaDao = new LojaDao();
    private final MovimentoDao movDao = new MovimentoDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try {
            req.setAttribute("lojas", lojaDao.listar());
            req.setAttribute("movimentos", movDao.listarUltimos(20));

            // Se escolheu uma loja, mostra so os departamentos dela
            String lojaParam = req.getParameter("lojaId");
            if (lojaParam != null && !lojaParam.isEmpty()) {
                int lojaId = Integer.parseInt(lojaParam);
                req.setAttribute("lojaEscolhida", lojaId);
                req.setAttribute("departamentos", lojaDao.listarDepartamentos(lojaId));
            }
        } catch (Exception e) {
            req.setAttribute("erro", "Erro no banco: " + e.getMessage());
        }
        req.getRequestDispatcher("/movimentos.jsp").forward(req, resp);   // VIEW
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        HttpSession sessao = req.getSession();
        try {
            Movimento m = new Movimento();
            m.setLojaId(Integer.parseInt(req.getParameter("lojaId")));
            m.setDptoId(Integer.parseInt(req.getParameter("dptoId")));
            m.setNotaFiscal(req.getParameter("notaFiscal"));
            m.setOp(req.getParameter("op"));
            m.setDescricao(req.getParameter("descricao"));
            m.setValor(Double.parseDouble(req.getParameter("valor").replace(",", ".")));
            movDao.registrar(m);
            sessao.setAttribute("mensagem", "Movimento registrado! O saldo da loja foi atualizado.");
        } catch (java.sql.SQLException e) {
            // erro do banco: o mais comum e escolher um departamento que nao existe na loja
            sessao.setAttribute("mensagem", "Nao foi possivel registrar: confira loja, departamento, tipo e valor (maior que zero).");
        } catch (Exception e) {
            sessao.setAttribute("mensagem", "Nao foi possivel registrar: preencha os campos corretamente.");
        }
        resp.sendRedirect(req.getContextPath() + "/movimentos");
    }
}
