package ufc.util;

import ufc.dao.ProdutoDAO;
import ufc.modelo.Carrinho;
import ufc.modelo.ItemVenda;
import ufc.modelo.Produto;

import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Leitura e gravação do carrinho no cookie.
 */
public final class CookieCarrinho {

    private static final String NOME = "iuve_carrinho";
    private static final int DURACAO = 30 * 24 * 60 * 60; // <- 30 dias

    private CookieCarrinho() {
    }

    public static Map<Integer, Integer> ler(HttpServletRequest request) {
        Map<Integer, Integer> quantidades = new LinkedHashMap<>();
        Cookie[] cookies = request.getCookies();
        if (cookies == null) {
            return quantidades;
        }
        for (Cookie cookie : cookies) {
            if (!NOME.equals(cookie.getName())) {
                continue;
            }
            for (String par : cookie.getValue().split("\\|")) {
                String[] partes = par.split(":");
                if (partes.length != 2) {
                    continue;
                }
                try {
                    int id = Integer.parseInt(partes[0]);
                    int quantidade = Integer.parseInt(partes[1]);
                    if (id > 0 && quantidade > 0) {
                        quantidades.put(id, quantidade);
                    }
                } catch (NumberFormatException e) {
                    // ignora o par quebrado e deixa o carrinho do jeito que tá
                }
            }
        }
        return quantidades;
    }

    public static void gravar(HttpServletRequest request, HttpServletResponse response,
                              Map<Integer, Integer> quantidades) {
        StringBuilder valor = new StringBuilder();
        for (Map.Entry<Integer, Integer> item : quantidades.entrySet()) {
            if (valor.length() > 0) {
                valor.append('|');
            }
            valor.append(item.getKey()).append(':').append(item.getValue());
        }
        Cookie cookie = new Cookie(NOME, valor.toString());
        cookie.setPath(request.getContextPath().isEmpty() ? "/" : request.getContextPath());
        cookie.setHttpOnly(true);
        cookie.setSecure(request.isSecure());
        cookie.setMaxAge(quantidades.isEmpty() ? 0 : DURACAO);
        response.addCookie(cookie);
    }

    public static void esvaziar(HttpServletRequest request, HttpServletResponse response) {
        gravar(request, response, new LinkedHashMap<>());
    }

    public static Carrinho carregar(HttpServletRequest request) {
        Map<Integer, Integer> quantidades = ler(request);
        List<ItemVenda> itens = new ArrayList<>();
        if (quantidades.isEmpty()) {
            return new Carrinho(itens);
        }
        Map<Integer, Produto> produtos = new ProdutoDAO().listarPorIds(quantidades.keySet());
        for (Map.Entry<Integer, Integer> item : quantidades.entrySet()) {
            Produto produto = produtos.get(item.getKey());
            if (produto != null && produto.isAtivo()) {
                itens.add(new ItemVenda(produto, item.getValue(), produto.getPreco()));
            }
        }
        return new Carrinho(itens);
    }
}
