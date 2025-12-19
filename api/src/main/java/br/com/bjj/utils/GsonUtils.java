package br.com.bjj.utils;

import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import com.google.gson.reflect.TypeToken;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class GsonUtils {

    private GsonUtils() {}


    public static Map<String, Object> toMap(String json) {
        Gson gson = new Gson();
        return gson.fromJson(json, new TypeToken<HashMap<String, Object>>(){}.getType());
    }

    public static List<Map<String, Object>> toListOfMap(String json) {
        Gson gson = new Gson();
        return gson.fromJson(json, new TypeToken<List<HashMap<String, Object>>>(){}.getType());
    }

    public static String toJson(Object anyObject) {
        Gson gson = new GsonBuilder().setPrettyPrinting().create();
        return gson.toJson(anyObject);
    }
}
