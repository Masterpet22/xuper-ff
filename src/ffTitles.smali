.method public final ffTitles(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)Lorg/json/JSONArray;
    .locals 8

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/NativeTvController;->getHost()Lcom/xupertv/plus/tv/MainActivity;

    move-result-object v1

    iget-object v1, v1, Lcom/xupertv/plus/tv/MainActivity;->provider:Lcom/xupertv/plus/tv/q;

    invoke-virtual {v1}, Lcom/xupertv/plus/tv/q;->q()Luq;

    move-result-object v0

    invoke-virtual {v1}, Lcom/xupertv/plus/tv/q;->x()Ljava/lang/String;

    move-result-object v1

    move-object v2, p1

    move-object v3, p2

    move-object v4, p3

    move v5, p4

    const/16 v6, 0x30

    new-instance v7, Lorg/json/JSONObject;

    invoke-direct {v7}, Lorg/json/JSONObject;-><init>()V

    invoke-virtual/range {v0 .. v7}, Luq;->u(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;IILorg/json/JSONObject;)Lorg/json/JSONArray;

    move-result-object v0

    return-object v0
.end method
