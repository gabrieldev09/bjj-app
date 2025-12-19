package br.com.bjj.utils;

import java.time.format.DateTimeFormatter;

public class Constantes {

    public static final DateTimeFormatter FORMATO_SERIALIZACAO_DATA_HORA_MINUTO_SEGUNDO = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");
    public static final DateTimeFormatter FORMATO_SERIALIZACAO_DATA = DateTimeFormatter.ofPattern("yyyy-MM-dd");

}
