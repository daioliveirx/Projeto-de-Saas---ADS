package br.impacta.api;

import com.google.gson.Gson;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.Collections;

/** Escreve a resposta da API sempre em JSON. */
public class Resposta {

    private static final Gson GSON = new Gson();

    public static void json(HttpServletResponse resp, int status, Object objeto) throws IOException {
        resp.setStatus(status);
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        resp.getWriter().write(GSON.toJson(objeto));
    }

    /** Resposta de erro: {"erro": "mensagem"} */
    public static void erro(HttpServletResponse resp, int status, String mensagem) throws IOException {
        json(resp, status, Collections.singletonMap("erro", mensagem));
    }
}
