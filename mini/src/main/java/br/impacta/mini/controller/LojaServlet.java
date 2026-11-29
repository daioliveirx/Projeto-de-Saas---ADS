package br.impacta.mini.controller;

import br.impacta.mini.dao.LojaDao;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/** CONTROLLER das lojas. GET mostra a tela; POST cadastra uma loja nova. */
@WebServlet("/lojas")
public class LojaServlet extends HttpServlet {

    private final LojaDao dao = new LojaDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try {
            req.setAttribute("lojas", dao.listar());
            req.setAttribute("cidades", dao.listarCidades());
        } catch (Exception e) {
            req.setAttribute("erro", "Erro no banco: " + e.getMessage());
        }
        req.getRequestDispatcher("/lojas.jsp").forward(req, resp);   // VIEW
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        HttpSession sessao = req.getSession();
        try {
            String nome = req.getParameter("nomeFantasia");
            int cidadeId = Integer.parseInt(req.getParameter("cidadeId"));
            if (nome == null || nome.trim().isEmpty()) {
                throw new IllegalArgumentException("Informe o nome da loja.");
            }
            dao.inserir(nome.trim(), cidadeId);
            sessao.setAttribute("mensagem", "Loja cadastrada com sucesso!");
        } catch (Exception e) {
            sessao.setAttribute("mensagem", "Não foi possível cadastrar: " + e.getMessage());
        }
        resp.sendRedirect(req.getContextPath() + "/lojas");
    }
}
