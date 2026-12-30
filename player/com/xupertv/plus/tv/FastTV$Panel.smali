.class final Lcom/xupertv/plus/tv/FastTV$Panel;
.super Landroid/view/View;
.source "FastTV.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xupertv/plus/tv/FastTV;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x12
    name = "Panel"
.end annotation


# instance fields
.field final paint:Landroid/graphics/Paint;

.field final synthetic this$0:Lcom/xupertv/plus/tv/FastTV;


# direct methods
.method constructor <init>(Lcom/xupertv/plus/tv/FastTV;)V
    .locals 1

    .line 125
    iput-object p1, p0, Lcom/xupertv/plus/tv/FastTV$Panel;->this$0:Lcom/xupertv/plus/tv/FastTV;

    invoke-static {p1}, Lcom/xupertv/plus/tv/FastTV;->access$0(Lcom/xupertv/plus/tv/FastTV;)Lcom/xupertv/plus/tv/MainActivity;

    move-result-object p1

    invoke-direct {p0, p1}, Landroid/view/View;-><init>(Landroid/content/Context;)V

    .line 124
    new-instance p1, Landroid/graphics/Paint;

    const/4 v0, 0x1

    invoke-direct {p1, v0}, Landroid/graphics/Paint;-><init>(I)V

    iput-object p1, p0, Lcom/xupertv/plus/tv/FastTV$Panel;->paint:Landroid/graphics/Paint;

    .line 125
    return-void
.end method


# virtual methods
.method box(Landroid/graphics/Canvas;FFFFFI)V
    .locals 9

    .line 132
    iget-object v0, p0, Lcom/xupertv/plus/tv/FastTV$Panel;->paint:Landroid/graphics/Paint;

    move/from16 v1, p7

    invoke-virtual {v0, v1}, Landroid/graphics/Paint;->setColor(I)V

    add-float v4, p2, p4

    add-float v5, p3, p5

    iget-object v8, p0, Lcom/xupertv/plus/tv/FastTV$Panel;->paint:Landroid/graphics/Paint;

    move v7, p6

    move-object v1, p1

    move v2, p2

    move v3, p3

    move v6, p6

    invoke-virtual/range {v1 .. v8}, Landroid/graphics/Canvas;->drawRoundRect(FFFFFFLandroid/graphics/Paint;)V

    .line 133
    return-void
.end method

.method center(Landroid/graphics/Canvas;Ljava/lang/String;FFI)V
    .locals 9

    .line 130
    sget-object v7, Landroid/graphics/Paint$Align;->CENTER:Landroid/graphics/Paint$Align;

    const/4 v8, 0x1

    const/high16 v3, 0x44200000    # 640.0f

    move-object v0, p0

    move-object v1, p1

    move-object v2, p2

    move v4, p3

    move v5, p4

    move v6, p5

    invoke-virtual/range {v0 .. v8}, Lcom/xupertv/plus/tv/FastTV$Panel;->text(Landroid/graphics/Canvas;Ljava/lang/String;FFFILandroid/graphics/Paint$Align;Z)V

    return-void
.end method

.method protected onDraw(Landroid/graphics/Canvas;)V
    .locals 20

    .line 135
    move-object/from16 v0, p0

    move-object/from16 v1, p1

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/FastTV$Panel;->getWidth()I

    move-result v2

    int-to-float v2, v2

    const/high16 v3, 0x44a00000    # 1280.0f

    div-float/2addr v2, v3

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/FastTV$Panel;->getHeight()I

    move-result v4

    int-to-float v4, v4

    const/high16 v5, 0x44340000    # 720.0f

    div-float/2addr v4, v5

    invoke-static {v2, v4}, Ljava/lang/Math;->min(FF)F

    move-result v2

    .line 136
    iget-object v4, v0, Lcom/xupertv/plus/tv/FastTV$Panel;->this$0:Lcom/xupertv/plus/tv/FastTV;

    invoke-static {v4}, Lcom/xupertv/plus/tv/FastTV;->access$1(Lcom/xupertv/plus/tv/FastTV;)Z

    move-result v4

    if-eqz v4, :cond_0

    const/high16 v4, -0x70000000

    goto :goto_0

    :cond_0
    const/high16 v4, 0x25000000

    :goto_0
    invoke-virtual {v1, v4}, Landroid/graphics/Canvas;->drawColor(I)V

    .line 137
    invoke-virtual {v0}, Lcom/xupertv/plus/tv/FastTV$Panel;->getWidth()I

    move-result v4

    int-to-float v4, v4

    mul-float/2addr v3, v2

    sub-float/2addr v4, v3

    const/high16 v3, 0x40000000    # 2.0f

    div-float/2addr v4, v3

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/FastTV$Panel;->getHeight()I

    move-result v6

    int-to-float v6, v6

    mul-float/2addr v5, v2

    sub-float/2addr v6, v5

    div-float/2addr v6, v3

    invoke-virtual {v1, v4, v6}, Landroid/graphics/Canvas;->translate(FF)V

    invoke-virtual {v1, v2, v2}, Landroid/graphics/Canvas;->scale(FF)V

    .line 138
    iget-object v2, v0, Lcom/xupertv/plus/tv/FastTV$Panel;->this$0:Lcom/xupertv/plus/tv/FastTV;

    invoke-static {v2}, Lcom/xupertv/plus/tv/FastTV;->access$1(Lcom/xupertv/plus/tv/FastTV;)Z

    move-result v2

    const v9, -0x1af6ec

    const v10, -0xd4d4d5

    const/4 v8, 0x0

    if-eqz v2, :cond_4

    .line 139
    const/high16 v6, 0x41c00000    # 24.0f

    const v7, -0x5f4f2ea

    const v2, 0x43a38000    # 327.0f

    const/high16 v3, 0x435b0000    # 219.0f

    const v4, 0x441c8000    # 626.0f

    const/high16 v5, 0x438d0000    # 282.0f

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/FastTV$Panel;->box(Landroid/graphics/Canvas;FFFFFI)V

    .line 140
    const/high16 v4, 0x41f00000    # 30.0f

    const v5, -0xa0701

    const-string v2, "\u00bfD\u00f3nde quieres continuar?"

    const v3, 0x438c8000    # 281.0f

    move-object/from16 v0, p0

    move-object/from16 v1, p1

    invoke-virtual/range {v0 .. v5}, Lcom/xupertv/plus/tv/FastTV$Panel;->center(Landroid/graphics/Canvas;Ljava/lang/String;FFI)V

    .line 141
    nop

    :goto_1
    const/4 v1, 0x2

    if-lt v8, v1, :cond_1

    .line 145
    return-void

    .line 142
    :cond_1
    mul-int/lit8 v11, v8, 0x4e

    add-int/lit16 v1, v11, 0x137

    int-to-float v3, v1

    iget-object v1, v0, Lcom/xupertv/plus/tv/FastTV$Panel;->this$0:Lcom/xupertv/plus/tv/FastTV;

    invoke-static {v1}, Lcom/xupertv/plus/tv/FastTV;->access$2(Lcom/xupertv/plus/tv/FastTV;)I

    move-result v1

    if-ne v1, v8, :cond_2

    move v7, v9

    goto :goto_2

    :cond_2
    move v7, v10

    :goto_2
    const v2, 0x43bb8000    # 375.0f

    const v4, 0x44048000    # 530.0f

    const/high16 v5, 0x42740000    # 61.0f

    const/high16 v6, 0x41500000    # 13.0f

    move-object/from16 v1, p1

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/FastTV$Panel;->box(Landroid/graphics/Canvas;FFFFFI)V

    .line 143
    if-nez v8, :cond_3

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "Continuar desde "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v2, v0, Lcom/xupertv/plus/tv/FastTV$Panel;->this$0:Lcom/xupertv/plus/tv/FastTV;

    invoke-static {v2}, Lcom/xupertv/plus/tv/FastTV;->access$3(Lcom/xupertv/plus/tv/FastTV;)I

    move-result v2

    invoke-static {v2}, Lcom/xupertv/plus/tv/Timeline;->time(I)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    goto :goto_3

    :cond_3
    const-string v1, "Reproducir desde el principio"

    :goto_3
    move-object v2, v1

    add-int/lit16 v11, v11, 0x15f

    int-to-float v3, v11

    const/high16 v4, 0x41b80000    # 23.0f

    const v5, -0xa0701

    move-object/from16 v1, p1

    invoke-virtual/range {v0 .. v5}, Lcom/xupertv/plus/tv/FastTV$Panel;->center(Landroid/graphics/Canvas;Ljava/lang/String;FFI)V

    .line 141
    add-int/lit8 v8, v8, 0x1

    goto :goto_1

    .line 147
    :cond_4
    iget-object v1, v0, Lcom/xupertv/plus/tv/FastTV$Panel;->this$0:Lcom/xupertv/plus/tv/FastTV;

    invoke-static {v1}, Lcom/xupertv/plus/tv/FastTV;->access$4(Lcom/xupertv/plus/tv/FastTV;)Z

    move-result v1

    const v11, -0x1af6ec

    if-eqz v1, :cond_a

    .line 148
    const/high16 v6, 0x41b00000    # 22.0f

    const v7, -0x5f4f2ea

    const/high16 v2, 0x438c0000    # 280.0f

    const/high16 v3, 0x43440000    # 196.0f

    const/high16 v4, 0x44340000    # 720.0f

    const/high16 v5, 0x43a40000    # 328.0f

    move-object/from16 v1, p1

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/FastTV$Panel;->box(Landroid/graphics/Canvas;FFFFFI)V

    .line 149
    const/high16 v4, 0x41f00000    # 30.0f

    const v5, -0xa0701

    const-string v2, "Ir al minuto"

    const/high16 v3, 0x43790000    # 249.0f

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v5}, Lcom/xupertv/plus/tv/FastTV$Panel;->center(Landroid/graphics/Canvas;Ljava/lang/String;FFI)V

    .line 150
    iget-object v1, v0, Lcom/xupertv/plus/tv/FastTV$Panel;->this$0:Lcom/xupertv/plus/tv/FastTV;

    invoke-static {v1}, Lcom/xupertv/plus/tv/FastTV;->access$5(Lcom/xupertv/plus/tv/FastTV;)I

    move-result v1

    invoke-static {v1}, Lcom/xupertv/plus/tv/Timeline;->time(I)Ljava/lang/String;

    move-result-object v1

    const-string v2, ":"

    invoke-virtual {v1, v2}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v12

    .line 151
    move v13, v8

    :goto_4
    const/4 v1, 0x3

    if-lt v13, v1, :cond_7

    .line 157
    iget-object v1, v0, Lcom/xupertv/plus/tv/FastTV$Panel;->this$0:Lcom/xupertv/plus/tv/FastTV;

    invoke-static {v1}, Lcom/xupertv/plus/tv/FastTV;->access$5(Lcom/xupertv/plus/tv/FastTV;)I

    move-result v1

    iget-object v2, v0, Lcom/xupertv/plus/tv/FastTV$Panel;->this$0:Lcom/xupertv/plus/tv/FastTV;

    invoke-static {v2}, Lcom/xupertv/plus/tv/FastTV;->access$7(Lcom/xupertv/plus/tv/FastTV;)I

    move-result v2

    if-lt v1, v2, :cond_5

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "Elige un tiempo anterior a "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v2, v0, Lcom/xupertv/plus/tv/FastTV$Panel;->this$0:Lcom/xupertv/plus/tv/FastTV;

    invoke-static {v2}, Lcom/xupertv/plus/tv/FastTV;->access$7(Lcom/xupertv/plus/tv/FastTV;)I

    move-result v2

    invoke-static {v2}, Lcom/xupertv/plus/tv/Timeline;->time(I)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    goto :goto_5

    :cond_5
    const-string v1, "\u2190 \u2192  Elegir campo      \u2191 \u2193  Ajustar"

    :goto_5
    move-object v2, v1

    iget-object v1, v0, Lcom/xupertv/plus/tv/FastTV$Panel;->this$0:Lcom/xupertv/plus/tv/FastTV;

    invoke-static {v1}, Lcom/xupertv/plus/tv/FastTV;->access$5(Lcom/xupertv/plus/tv/FastTV;)I

    move-result v1

    iget-object v3, v0, Lcom/xupertv/plus/tv/FastTV$Panel;->this$0:Lcom/xupertv/plus/tv/FastTV;

    invoke-static {v3}, Lcom/xupertv/plus/tv/FastTV;->access$7(Lcom/xupertv/plus/tv/FastTV;)I

    move-result v3

    if-lt v1, v3, :cond_6

    const/16 v1, -0x5600

    goto :goto_6

    :cond_6
    const v1, -0xa0701

    :goto_6
    move v5, v1

    const/high16 v3, 0x43df0000    # 446.0f

    const/high16 v4, 0x41a80000    # 21.0f

    move-object/from16 v1, p1

    invoke-virtual/range {v0 .. v5}, Lcom/xupertv/plus/tv/FastTV$Panel;->center(Landroid/graphics/Canvas;Ljava/lang/String;FFI)V

    .line 158
    const/high16 v4, 0x41900000    # 18.0f

    const v5, -0x41341c

    const-string v2, "OK  Reproducir      \u00b7      Atr\u00e1s  Volver a la barra"

    const/high16 v3, 0x43f40000    # 488.0f

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v5}, Lcom/xupertv/plus/tv/FastTV$Panel;->center(Landroid/graphics/Canvas;Ljava/lang/String;FFI)V

    return-void

    .line 152
    :cond_7
    mul-int/lit16 v1, v13, 0x82

    add-int/lit16 v1, v1, 0x1fe

    int-to-float v8, v1

    .line 153
    const/high16 v1, 0x42580000    # 54.0f

    sub-float v2, v8, v1

    iget-object v1, v0, Lcom/xupertv/plus/tv/FastTV$Panel;->this$0:Lcom/xupertv/plus/tv/FastTV;

    invoke-static {v1}, Lcom/xupertv/plus/tv/FastTV;->access$6(Lcom/xupertv/plus/tv/FastTV;)I

    move-result v1

    if-ne v1, v13, :cond_8

    move v7, v9

    goto :goto_7

    :cond_8
    move v7, v10

    :goto_7
    const/high16 v3, 0x438b0000    # 278.0f

    const/high16 v4, 0x42d80000    # 108.0f

    const/high16 v5, 0x42ac0000    # 86.0f

    const/high16 v6, 0x41700000    # 15.0f

    move-object/from16 v1, p1

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/FastTV$Panel;->box(Landroid/graphics/Canvas;FFFFFI)V

    .line 154
    aget-object v2, v12, v13

    sget-object v7, Landroid/graphics/Paint$Align;->CENTER:Landroid/graphics/Paint$Align;

    move v3, v8

    const/4 v8, 0x1

    const v4, 0x43a88000    # 337.0f

    const/high16 v5, 0x42300000    # 44.0f

    const v6, -0xa0701

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v8}, Lcom/xupertv/plus/tv/FastTV$Panel;->text(Landroid/graphics/Canvas;Ljava/lang/String;FFFILandroid/graphics/Paint$Align;Z)V

    .line 155
    const-string v1, "Minutos"

    const-string v2, "Segundos"

    const-string v4, "Horas"

    filled-new-array {v4, v1, v2}, [Ljava/lang/String;

    move-result-object v1

    aget-object v2, v1, v13

    iget-object v1, v0, Lcom/xupertv/plus/tv/FastTV$Panel;->this$0:Lcom/xupertv/plus/tv/FastTV;

    invoke-static {v1}, Lcom/xupertv/plus/tv/FastTV;->access$6(Lcom/xupertv/plus/tv/FastTV;)I

    move-result v1

    if-ne v1, v13, :cond_9

    move v6, v11

    goto :goto_8

    :cond_9
    const v1, -0x41341c

    move v6, v1

    :goto_8
    sget-object v7, Landroid/graphics/Paint$Align;->CENTER:Landroid/graphics/Paint$Align;

    const/4 v8, 0x0

    const/high16 v4, 0x43c50000    # 394.0f

    const/high16 v5, 0x41880000    # 17.0f

    move-object/from16 v1, p1

    invoke-virtual/range {v0 .. v8}, Lcom/xupertv/plus/tv/FastTV$Panel;->text(Landroid/graphics/Canvas;Ljava/lang/String;FFFILandroid/graphics/Paint$Align;Z)V

    .line 151
    move-object v6, v0

    add-int/lit8 v13, v13, 0x1

    goto/16 :goto_4

    .line 160
    :cond_a
    move-object v6, v0

    iget-object v0, v6, Lcom/xupertv/plus/tv/FastTV$Panel;->paint:Landroid/graphics/Paint;

    new-instance v12, Landroid/graphics/LinearGradient;

    const/high16 v18, -0x1000000

    sget-object v19, Landroid/graphics/Shader$TileMode;->CLAMP:Landroid/graphics/Shader$TileMode;

    const/4 v13, 0x0

    const/high16 v14, 0x43c80000    # 400.0f

    const/4 v15, 0x0

    const/high16 v16, 0x44340000    # 720.0f

    const/16 v17, 0x0

    invoke-direct/range {v12 .. v19}, Landroid/graphics/LinearGradient;-><init>(FFFFIILandroid/graphics/Shader$TileMode;)V

    invoke-virtual {v0, v12}, Landroid/graphics/Paint;->setShader(Landroid/graphics/Shader;)Landroid/graphics/Shader;

    .line 161
    const/high16 v4, 0x44340000    # 720.0f

    iget-object v5, v6, Lcom/xupertv/plus/tv/FastTV$Panel;->paint:Landroid/graphics/Paint;

    const/4 v1, 0x0

    const/high16 v2, 0x43c80000    # 400.0f

    const/high16 v3, 0x44a00000    # 1280.0f

    move-object/from16 v0, p1

    invoke-virtual/range {v0 .. v5}, Landroid/graphics/Canvas;->drawRect(FFFFLandroid/graphics/Paint;)V

    iget-object v0, v6, Lcom/xupertv/plus/tv/FastTV$Panel;->paint:Landroid/graphics/Paint;

    const/4 v9, 0x0

    invoke-virtual {v0, v9}, Landroid/graphics/Paint;->setShader(Landroid/graphics/Shader;)Landroid/graphics/Shader;

    .line 162
    iget-object v0, v6, Lcom/xupertv/plus/tv/FastTV$Panel;->this$0:Lcom/xupertv/plus/tv/FastTV;

    invoke-static {v0}, Lcom/xupertv/plus/tv/FastTV;->access$8(Lcom/xupertv/plus/tv/FastTV;)I

    move-result v0

    int-to-float v0, v0

    const/high16 v1, 0x448c0000    # 1120.0f

    mul-float/2addr v0, v1

    iget-object v1, v6, Lcom/xupertv/plus/tv/FastTV$Panel;->this$0:Lcom/xupertv/plus/tv/FastTV;

    invoke-static {v1}, Lcom/xupertv/plus/tv/FastTV;->access$7(Lcom/xupertv/plus/tv/FastTV;)I

    move-result v1

    int-to-float v1, v1

    div-float/2addr v0, v1

    const/high16 v1, 0x42a00000    # 80.0f

    add-float v10, v0, v1

    .line 163
    const v0, 0x448d2000    # 1129.0f

    invoke-static {v0, v10}, Ljava/lang/Math;->min(FF)F

    move-result v0

    const/high16 v1, 0x43170000    # 151.0f

    invoke-static {v1, v0}, Ljava/lang/Math;->max(FF)F

    move-result v8

    .line 164
    const/high16 v0, 0x428e0000    # 71.0f

    sub-float v2, v8, v0

    const/high16 v6, 0x41400000    # 12.0f

    const v7, -0x1af6ec

    const/high16 v3, 0x43f40000    # 488.0f

    const/high16 v4, 0x430e0000    # 142.0f

    const/high16 v5, 0x42440000    # 49.0f

    move-object/from16 v0, p0

    move-object/from16 v1, p1

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/FastTV$Panel;->box(Landroid/graphics/Canvas;FFFFFI)V

    .line 165
    iget-object v1, v0, Lcom/xupertv/plus/tv/FastTV$Panel;->this$0:Lcom/xupertv/plus/tv/FastTV;

    invoke-static {v1}, Lcom/xupertv/plus/tv/FastTV;->access$8(Lcom/xupertv/plus/tv/FastTV;)I

    move-result v1

    invoke-static {v1}, Lcom/xupertv/plus/tv/Timeline;->time(I)Ljava/lang/String;

    move-result-object v2

    sget-object v7, Landroid/graphics/Paint$Align;->CENTER:Landroid/graphics/Paint$Align;

    move v3, v8

    const/4 v8, 0x1

    const v4, 0x44024000    # 521.0f

    const/high16 v5, 0x41c00000    # 24.0f

    const v6, -0xa0701

    move-object/from16 v1, p1

    invoke-virtual/range {v0 .. v8}, Lcom/xupertv/plus/tv/FastTV$Panel;->text(Landroid/graphics/Canvas;Ljava/lang/String;FFFILandroid/graphics/Paint$Align;Z)V

    .line 166
    const/high16 v6, 0x40800000    # 4.0f

    const v7, 0x70ffffff

    const/high16 v2, 0x42a00000    # 80.0f

    const/high16 v3, 0x440b0000    # 556.0f

    const/high16 v4, 0x448c0000    # 1120.0f

    const/high16 v5, 0x40e00000    # 7.0f

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/FastTV$Panel;->box(Landroid/graphics/Canvas;FFFFFI)V

    .line 167
    move-object v8, v0

    iget-object v0, v8, Lcom/xupertv/plus/tv/FastTV$Panel;->paint:Landroid/graphics/Paint;

    new-instance v12, Landroid/graphics/LinearGradient;

    const v18, -0x1af6ec

    sget-object v19, Landroid/graphics/Shader$TileMode;->CLAMP:Landroid/graphics/Shader$TileMode;

    const/high16 v13, 0x42a00000    # 80.0f

    const/4 v14, 0x0

    const/high16 v15, 0x44960000    # 1200.0f

    const/16 v16, 0x0

    const v17, -0x1af6ec

    invoke-direct/range {v12 .. v19}, Landroid/graphics/LinearGradient;-><init>(FFFFIILandroid/graphics/Shader$TileMode;)V

    invoke-virtual {v0, v12}, Landroid/graphics/Paint;->setShader(Landroid/graphics/Shader;)Landroid/graphics/Shader;

    .line 168
    iget-object v7, v8, Lcom/xupertv/plus/tv/FastTV$Panel;->paint:Landroid/graphics/Paint;

    const/high16 v1, 0x42a00000    # 80.0f

    const/high16 v2, 0x440b0000    # 556.0f

    const v4, 0x440cc000    # 563.0f

    const/high16 v5, 0x40800000    # 4.0f

    move-object/from16 v0, p1

    move v3, v10

    invoke-virtual/range {v0 .. v7}, Landroid/graphics/Canvas;->drawRoundRect(FFFFFFLandroid/graphics/Paint;)V

    move-object v1, v0

    iget-object v0, v8, Lcom/xupertv/plus/tv/FastTV$Panel;->paint:Landroid/graphics/Paint;

    invoke-virtual {v0, v9}, Landroid/graphics/Paint;->setShader(Landroid/graphics/Shader;)Landroid/graphics/Shader;

    .line 169
    iget-object v0, v8, Lcom/xupertv/plus/tv/FastTV$Panel;->paint:Landroid/graphics/Paint;

    invoke-virtual {v0, v11}, Landroid/graphics/Paint;->setColor(I)V

    const/high16 v0, 0x41300000    # 11.0f

    iget-object v2, v8, Lcom/xupertv/plus/tv/FastTV$Panel;->paint:Landroid/graphics/Paint;

    const v4, 0x440bc000    # 559.0f

    invoke-virtual {v1, v3, v4, v0, v2}, Landroid/graphics/Canvas;->drawCircle(FFFLandroid/graphics/Paint;)V

    iget-object v0, v8, Lcom/xupertv/plus/tv/FastTV$Panel;->paint:Landroid/graphics/Paint;

    const/4 v2, -0x1

    invoke-virtual {v0, v2}, Landroid/graphics/Paint;->setColor(I)V

    const/high16 v0, 0x41000000    # 8.0f

    iget-object v2, v8, Lcom/xupertv/plus/tv/FastTV$Panel;->paint:Landroid/graphics/Paint;

    invoke-virtual {v1, v3, v4, v0, v2}, Landroid/graphics/Canvas;->drawCircle(FFFLandroid/graphics/Paint;)V

    .line 170
    iget-object v0, v8, Lcom/xupertv/plus/tv/FastTV$Panel;->this$0:Lcom/xupertv/plus/tv/FastTV;

    invoke-static {v0}, Lcom/xupertv/plus/tv/FastTV;->access$3(Lcom/xupertv/plus/tv/FastTV;)I

    move-result v0

    invoke-static {v0}, Lcom/xupertv/plus/tv/Timeline;->time(I)Ljava/lang/String;

    move-result-object v2

    sget-object v7, Landroid/graphics/Paint$Align;->LEFT:Landroid/graphics/Paint$Align;

    const/4 v8, 0x1

    const/high16 v3, 0x42a00000    # 80.0f

    const v4, 0x44164000    # 601.0f

    const/high16 v5, 0x41a80000    # 21.0f

    const v6, -0xa0701

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v8}, Lcom/xupertv/plus/tv/FastTV$Panel;->text(Landroid/graphics/Canvas;Ljava/lang/String;FFFILandroid/graphics/Paint$Align;Z)V

    .line 171
    new-instance v1, Ljava/lang/StringBuilder;

    iget-object v2, v0, Lcom/xupertv/plus/tv/FastTV$Panel;->this$0:Lcom/xupertv/plus/tv/FastTV;

    invoke-static {v2}, Lcom/xupertv/plus/tv/FastTV;->access$9(Lcom/xupertv/plus/tv/FastTV;)I

    move-result v2

    if-lez v2, :cond_b

    const-string v2, "+"

    goto :goto_9

    :cond_b
    const-string v2, "\u2212"

    :goto_9
    invoke-static {v2}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v2, v0, Lcom/xupertv/plus/tv/FastTV$Panel;->this$0:Lcom/xupertv/plus/tv/FastTV;

    invoke-static {v2}, Lcom/xupertv/plus/tv/FastTV;->access$10(Lcom/xupertv/plus/tv/FastTV;)I

    move-result v2

    const/16 v3, 0x3c

    if-lt v2, v3, :cond_c

    new-instance v2, Ljava/lang/StringBuilder;

    iget-object v4, v0, Lcom/xupertv/plus/tv/FastTV$Panel;->this$0:Lcom/xupertv/plus/tv/FastTV;

    invoke-static {v4}, Lcom/xupertv/plus/tv/FastTV;->access$10(Lcom/xupertv/plus/tv/FastTV;)I

    move-result v4

    div-int/2addr v4, v3

    invoke-static {v4}, Ljava/lang/String;->valueOf(I)Ljava/lang/String;

    move-result-object v3

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-string v3, " min"

    goto :goto_a

    :cond_c
    new-instance v2, Ljava/lang/StringBuilder;

    iget-object v3, v0, Lcom/xupertv/plus/tv/FastTV$Panel;->this$0:Lcom/xupertv/plus/tv/FastTV;

    invoke-static {v3}, Lcom/xupertv/plus/tv/FastTV;->access$10(Lcom/xupertv/plus/tv/FastTV;)I

    move-result v3

    invoke-static {v3}, Ljava/lang/String;->valueOf(I)Ljava/lang/String;

    move-result-object v3

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-string v3, " s"

    :goto_a
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    const/high16 v4, 0x41a80000    # 21.0f

    const v5, -0x1af6ec

    const v3, 0x44164000    # 601.0f

    move-object/from16 v1, p1

    invoke-virtual/range {v0 .. v5}, Lcom/xupertv/plus/tv/FastTV$Panel;->center(Landroid/graphics/Canvas;Ljava/lang/String;FFI)V

    .line 172
    iget-object v1, v0, Lcom/xupertv/plus/tv/FastTV$Panel;->this$0:Lcom/xupertv/plus/tv/FastTV;

    invoke-static {v1}, Lcom/xupertv/plus/tv/FastTV;->access$7(Lcom/xupertv/plus/tv/FastTV;)I

    move-result v1

    invoke-static {v1}, Lcom/xupertv/plus/tv/Timeline;->time(I)Ljava/lang/String;

    move-result-object v2

    sget-object v7, Landroid/graphics/Paint$Align;->RIGHT:Landroid/graphics/Paint$Align;

    const/4 v8, 0x1

    const/high16 v3, 0x44960000    # 1200.0f

    const v4, 0x44164000    # 601.0f

    const/high16 v5, 0x41a80000    # 21.0f

    const v6, -0xa0701

    move-object/from16 v1, p1

    invoke-virtual/range {v0 .. v8}, Lcom/xupertv/plus/tv/FastTV$Panel;->text(Landroid/graphics/Canvas;Ljava/lang/String;FFFILandroid/graphics/Paint$Align;Z)V

    .line 173
    const/high16 v4, 0x41a00000    # 20.0f

    const v5, -0xa0701

    const-string v2, "\u2190 \u2192  Desplazar     \u00b7     \u2191  Ir al minuto     \u00b7     OK  Reproducir     \u00b7     Atr\u00e1s  Cancelar"

    const v3, 0x44244000    # 657.0f

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v5}, Lcom/xupertv/plus/tv/FastTV$Panel;->center(Landroid/graphics/Canvas;Ljava/lang/String;FFI)V

    move-object/from16 v0, p0

    move-object/from16 v1, p1

    iget-object v2, v0, Lcom/xupertv/plus/tv/FastTV$Panel;->this$0:Lcom/xupertv/plus/tv/FastTV;

    invoke-static {v0, v1, v2}, Lcom/xupertv/plus/tv/FilmStrip;->draw(Landroid/view/View;Landroid/graphics/Canvas;Lcom/xupertv/plus/tv/FastTV;)V

    return-void
.end method

.method text(Landroid/graphics/Canvas;Ljava/lang/String;FFFILandroid/graphics/Paint$Align;Z)V
    .locals 1

    .line 127
    iget-object v0, p0, Lcom/xupertv/plus/tv/FastTV$Panel;->paint:Landroid/graphics/Paint;

    invoke-virtual {v0, p6}, Landroid/graphics/Paint;->setColor(I)V

    iget-object p6, p0, Lcom/xupertv/plus/tv/FastTV$Panel;->paint:Landroid/graphics/Paint;

    invoke-virtual {p6, p7}, Landroid/graphics/Paint;->setTextAlign(Landroid/graphics/Paint$Align;)V

    iget-object p6, p0, Lcom/xupertv/plus/tv/FastTV$Panel;->paint:Landroid/graphics/Paint;

    invoke-virtual {p6, p5}, Landroid/graphics/Paint;->setTextSize(F)V

    iget-object p5, p0, Lcom/xupertv/plus/tv/FastTV$Panel;->paint:Landroid/graphics/Paint;

    if-eqz p8, :cond_0

    sget-object p6, Landroid/graphics/Typeface;->DEFAULT_BOLD:Landroid/graphics/Typeface;

    goto :goto_0

    :cond_0
    sget-object p6, Landroid/graphics/Typeface;->DEFAULT:Landroid/graphics/Typeface;

    :goto_0
    invoke-virtual {p5, p6}, Landroid/graphics/Paint;->setTypeface(Landroid/graphics/Typeface;)Landroid/graphics/Typeface;

    .line 128
    iget-object p5, p0, Lcom/xupertv/plus/tv/FastTV$Panel;->paint:Landroid/graphics/Paint;

    invoke-virtual {p1, p2, p3, p4, p5}, Landroid/graphics/Canvas;->drawText(Ljava/lang/String;FFLandroid/graphics/Paint;)V

    .line 129
    return-void
.end method
