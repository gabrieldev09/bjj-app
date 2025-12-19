package br.com.bjj.data;

import java.util.List;

public record AulaDTO(
        String id,
        String nome,
        String descricao,
        String urlImagemCapa,
        String urlVideo,
        int ordem,
        int duracaoEmSegundos,
        boolean habilitado,
        List<String> categorias /* ids das categorias */
) {}