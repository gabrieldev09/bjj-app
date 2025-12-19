package br.com.bjj.data;

import java.util.List;

public record ModuloDTO(
        String id,
        String nome,
        String descricao,
        String urlImagemCapa,
        int ordem,
        boolean habilitado,
        List<AulaDTO> aulas
) {}