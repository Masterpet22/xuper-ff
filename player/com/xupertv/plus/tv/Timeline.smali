.class final Lcom/xupertv/plus/tv/Timeline;
.super Ljava/lang/Object;
.source "Timeline.java"


# direct methods
.method constructor <init>()V
    .locals 0

    .line 2
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method static adjust(IIII)I
    .locals 4

    .line 7
    const/16 v0, 0x3c

    const/16 v1, 0xe10

    const/4 v2, 0x1

    if-nez p1, :cond_0

    move v3, v1

    goto :goto_0

    :cond_0
    if-ne p1, v2, :cond_1

    move v3, v0

    goto :goto_0

    :cond_1
    move v3, v2

    .line 8
    :goto_0
    if-nez p1, :cond_2

    sub-int/2addr p3, v2

    div-int/2addr p3, v1

    add-int/lit8 v0, p3, 0x1

    .line 9
    :cond_2
    div-int p1, p0, v3

    rem-int/2addr p1, v0

    .line 10
    add-int/2addr p2, p1

    add-int/2addr p2, v0

    rem-int/2addr p2, v0

    sub-int/2addr p2, p1

    mul-int/2addr p2, v3

    add-int/2addr p0, p2

    return p0
.end method

.method static move(IIJI)I
    .locals 0

    .line 4
    add-int/lit8 p4, p4, -0x1

    invoke-static {p2, p3}, Lcom/xupertv/plus/tv/Timeline;->step(J)I

    move-result p2

    mul-int/2addr p1, p2

    add-int/2addr p0, p1

    invoke-static {p4, p0}, Ljava/lang/Math;->min(II)I

    move-result p0

    const/4 p1, 0x0

    invoke-static {p1, p0}, Ljava/lang/Math;->max(II)I

    move-result p0

    return p0
.end method

.method static step(J)I
    .locals 2

    .line 3
    const-wide/16 v0, 0x1770

    cmp-long v0, p0, v0

    if-ltz v0, :cond_0

    const/16 p0, 0x258

    goto :goto_0

    :cond_0
    const-wide/16 v0, 0xfa0

    cmp-long v0, p0, v0

    if-ltz v0, :cond_1

    const/16 p0, 0x12c

    goto :goto_0

    :cond_1
    const-wide/16 v0, 0x7d0

    cmp-long v0, p0, v0

    if-ltz v0, :cond_2

    const/16 p0, 0x3c

    goto :goto_0

    :cond_2
    const-wide/16 v0, 0x3e8

    cmp-long p0, p0, v0

    if-ltz p0, :cond_3

    const/16 p0, 0x1e

    goto :goto_0

    :cond_3
    const/16 p0, 0xa

    :goto_0
    return p0
.end method

.method static time(I)Ljava/lang/String;
    .locals 3

    .line 5
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    div-int/lit16 v1, p0, 0xe10

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    div-int/lit8 v2, p0, 0x3c

    rem-int/lit8 v2, v2, 0x3c

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    rem-int/lit8 p0, p0, 0x3c

    invoke-static {p0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object p0

    filled-new-array {v1, v2, p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string v1, "%02d:%02d:%02d"

    invoke-static {v0, v1, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method
