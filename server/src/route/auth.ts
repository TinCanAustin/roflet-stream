import { Router } from "express";
import type { Request, Response } from "express";
import type { authType } from "../dtos/auth.dot.ts";
import { config } from "dotenv";
import { S3Client, ObjectCannedACL } from "@aws-sdk/client-s3";
import { Upload } from "@aws-sdk/lib-storage";
import multer from "multer";
import fs from 'fs';
import { v4 } from "uuid";
import path from 'path';
import type { bio } from "../dtos/audio.dot.ts";
import type { Songs } from "../drizzel/schema.ts";
import { deleteSong, insertSong } from "../drizzel/query.ts";
import { fileURLToPath } from "url";
import { unlink } from "fs/promises";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

config({path: path.resolve(__dirname, "../.env")});

const authRouter = Router();
const s3 = new S3Client({region: process.env.AWS_REGION as string});

const upload = multer({
    dest: "upload/",
    fileFilter: (req, file, cb)=>{
        if(file.fieldname == "file" && file.mimetype.startsWith("audio")){
            return cb(null, true);
        }
        if(file.fieldname == "thumbnail" && file.mimetype.startsWith("image")){
            return cb(null, true);
        }
        return cb(new Error(`Incorrect file format for ${file.fieldname}`));
    }
});

const uploadFields = upload.fields([
    {name: "file", maxCount: 1},
    {name: "thumbnail", maxCount: 1}
]);

const createReadStream = fs.createReadStream;

const Bucket = process.env.AWS_S3_BUCKET;
if (!Bucket) throw new Error("AWS_S3_BUCKET is not set");

async function uploadToS3(file:Express.Multer.File, key: string) {
    const s3Upload = new Upload({
        client: s3,
        params: {
            Bucket: process.env.AWS_S3_BUCKET as string,
            Key: key,
            Body: createReadStream(file.path),
            ContentType: file.mimetype,
        }
    });
    return s3Upload.done();
}

authRouter.post("/", 
    (req: Request<{}, {}, authType>, res: Response)=>{
        const username = req.body.username;
        const password = req.body.password;

        if(username != process.env.AUTH_USERNAME || password != process.env.AUTH_PASSWORD){
            res.status(401).json({"error" : true, "message" : "invalid username or password"});
            return;
        }
        //@ts-ignore
        req.session.auth = true;
        res.status(200).json({"error": false, "message": "Login sucessful"});
    }
);

authRouter.get("/validate", 
    (req: Request, res: Response)=>{
        // @ts-ignore
        if(!req.session.auth){
            res.status(200).json({'error': false, 'valid': false});
            return;
        };
        res.status(200).json({'error': false, 'valid': true});
    }
);

authRouter.post("/upload", uploadFields,
    async (req: Request<{}, {}, bio>, res: Response)=>{
        // @ts-ignore
        if(!req.session.auth){
            res.status(401).json({'error': true, 'message': "Not logged in"});
            return;
        };

        const files = req.files as {[fields: string]: Express.Multer.File[]} | undefined;

        const audioFile = files?.["file"]?.[0];
        const imageFile = files?.["thumbnail"]?.[0];

        const name = req.body.name;
        const artist = req.body.artist;
        const fileType = req.body.fileFormat;

        if(audioFile && imageFile && name != undefined && artist != undefined && fileType != undefined){
            const id = v4();
            const fileKey = `audio/${id}-${name}${fileType}`;
            const imageKey = `thumbnails/${id}-${path.extname(imageFile.originalname)}`;

            try{
                const imageData = await uploadToS3(imageFile, imageKey);
                const songData = await uploadToS3(audioFile, fileKey);

                const _bio : Songs = {
                    id: id,
                    name: name,
                    artist: artist,
                    fileFormat: fileType,
                    thumbnail_link: imageData.Location as string
                }
                await insertSong(_bio);

                return res.status(200).send({
                    error: false,
                    body: {
                        message: "File Uploaded",
                        url: songData.Location,
                        thumbnail: imageData.Location
                    }
                });
            }catch(err){
                await deleteSong(id);
                return res.status(500).send({
                    error: true,
                    message: "Something went wrong"
                });
            }finally{
                await Promise.all([unlink(audioFile.path), unlink(imageFile.path)].map(p=> p.catch(()=>{})));
            }
        }else{
            await Promise.all([audioFile, imageFile].filter(Boolean).map(f => unlink(f!.path).catch(() => {})));
            return res.status(400).send({
                error: true,
                message: "Missing required fields or file."
            });
        }
    }
);

export default authRouter;